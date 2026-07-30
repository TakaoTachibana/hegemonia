using System;
using System.Threading;
using System.Threading.Tasks;
using Hegemonia.StateEngine.Ipc;

namespace Hegemonia.StateEngine;

internal static class Program {
	private static async Task Main(string[] args) {
		Console.WriteLine("=============================================");
		Console.WriteLine("   Hegemonia State & CSD Engine (.NET 10)");
		Console.WriteLine("=============================================");

		using var cts = new CancellationTokenSource();
		Console.CancelKeyPress += (_, e) => {
			e.Cancel = true;
			cts.Cancel();
		};

		var server = new UdsServer("/tmp/hegemonia.sock");
		await server.StartAsync(cts.Token);
	}
}

