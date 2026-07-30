using System;
using System.IO;
using System.Net.Sockets;
using System.Runtime.InteropServices;
using System.Threading;
using System.Threading.Tasks;
using Hegemonia.StateEngine.Buffers;

namespace Hegemonia.StateEngine.Ipc;

public sealed class UdsServer {
	private readonly string _socketPath;

	public UdsServer(string socketPath = "/tmp/hegemonia.sock") {
		_socketPath = socketPath;
	}

	public async Task StartAsync(CancellationToken cancellationToken) {
		if (File.Exists(_socketPath)) {
			File.Delete(_socketPath);
		}

		using var serverSocket = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
		using var publisher = new CsdPublisher();
		var endPoint = new UnixDomainSocketEndPoint(_socketPath);

		serverSocket.Bind(endPoint);
		serverSocket.Listen(10);
		Console.WriteLine($"[C# StateEngine] Listening on Unix Domaina Socket: {_socketPath}");

		while (!cancellationToken.IsCancellationRequested) {
			try {
				using var clientSocket = await serverSocket.AcceptAsync(cancellationToken);
				Console.WriteLine("[C# StateEngine] Go Harverster connected!");

				var csd = new OnlineCsdCalculator(100);
				long eventCount = 0;
				long lastTimeNs = 0;

				byte[] buffer = new byte[32];

				while (clientSocket.Connected && !cancellationToken.IsCancellationRequested) {
					int totalRead = 0;
					while (totalRead < 32) {
						int read = await clientSocket.ReceiveAsync(
								buffer.AsMemory(totalRead, 32 - totalRead),
								SocketFlags.None,
								cancellationToken);

						if (read == 0) {
							break;
						}
						totalRead += read;
					}

					if (totalRead < 32) {
						break;
					}

					ref readonly var evt = ref MemoryMarshal.AsRef<AttentionEvent>(buffer);

					if (evt.IsValid) {
						eventCount++;
						
						if (lastTimeNs > 0) {
							double intervalMs = (evt.TimestampNs - lastTimeNs) / 1_000.0;
							csd.Push(intervalMs);
							publisher.Publish(csd.AutocorrelationLag1, csd.Variance, (ulong)evt.TimestampNs);

							if (eventCount % 100 == 0) {
								Console.WriteLine($"[C# StateEngine] Events: {eventCount} | Type: {evt.EventType,-6 } | " +
										$"Interval Variance (sigma^2): {csd.Variance,10:F2} | AR(1): {csd.AutocorrelationLag1,7:F4}");
							}
						}
						lastTimeNs = evt.TimestampNs;
					}
				}
			} catch (OperationCanceledException) {
				break;
			} catch (Exception ex) {
				Console.WriteLine($"[C# StateEngine] Connection error: {ex. Message}");
			}
		}

		if (File.Exists(_socketPath)) {
			File.Delete(_socketPath);
		}
	}
}

			


				 
