using System;
using System.IO;
using System.IO.MemoryMappedFiles;
using System.Runtime.InteropServices;

namespace Hegemonia.StateEngine.Ipc;

[StructLayout(LayoutKind.Sequential, Pack = 8)]
public struct CsdMetrics {
	public ulong Sequence;
	public double Ar1;
	public double Variance;
	public ulong TimestampNs;
}

public sealed class CsdPublisher : IDisposable {
	private const string ShmPath = "/dev/shm/hegemonia_csd.dat";
	private readonly MemoryMappedFile _mmf;
	private readonly MemoryMappedViewAccessor _accessor;
	private ulong _sequence = 0;

	public CsdPublisher() {
		var fileStream = new FileStream(ShmPath, FileMode.Create, FileAccess.ReadWrite, FileShare.ReadWrite);
		fileStream.SetLength(32);
		_mmf = MemoryMappedFile.CreateFromFile(fileStream, null, 32, MemoryMappedFileAccess.ReadWrite, HandleInheritability.None, false);
		_accessor = _mmf.CreateViewAccessor(0, 32, MemoryMappedFileAccess.ReadWrite);
	}

	public void Publish(double ar1, double variance, ulong timestampNs) {
		_sequence++;
		var metrics = new CsdMetrics {
			Sequence = _sequence,
			Ar1 = ar1,
			Variance = variance,
			TimestampNs = timestampNs
		};

		_accessor.Write(0, ref metrics);
	}

	public void Dispose() {
		_accessor.Dispose();
		_mmf.Dispose();
		if (File.Exists(ShmPath)) {
			File.Delete(ShmPath);
		}
	}
}


