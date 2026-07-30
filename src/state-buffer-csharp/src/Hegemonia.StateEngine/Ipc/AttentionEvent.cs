using System.Runtime.InteropServices;

namespace Hegemonia.StateEngine.Ipc;

public enum EventType : byte {
	Unknown = 0,
	Repost = 1,
	Like = 2,
	Follow = 3,
	Quote = 4
}

[StructLayout(LayoutKind.Sequential, Pack = 1, Size = 32)]
public readonly struct AttentionEvent {
	public readonly uint Magic;
	public readonly EventType EventType;
	private readonly byte _pad0;
	private readonly byte _pad1;
	private readonly byte _pad2;
	public readonly long TimestampNs;
	public readonly ulong SourceActorHash;
	public readonly ulong TargetActorHash;

	public const uint ExpectedMagic = 0x48454745;

	public bool IsValid => Magic == ExpectedMagic;
}


