package packet

import (
	"encoding/binary"
	"hash/fnv"
)


const MagicHeader uint32 = 0x48454745

type EventType uint8

const (
	EventTypeUnknown EventType = 0
	EventTypeRepost EventType = 1
	EventTypeLike EventType = 2
	EventTypeFollow EventType = 3
	EventTypeQuote EventType = 4
)

type AttentionEvent struct {
	Magic uint32
	EventType EventType
	_ [3]byte
	TimestampNs int64
	SourceActorHash uint64
	TargetActorHash uint64
}

func (e *AttentionEvent) Encode() []byte {
	buf := make([]byte, 32)
	binary.LittleEndian.PutUint32(buf[0:4], e.Magic)
	buf[4] = byte(e.EventType)
	binary.LittleEndian.PutUint64(buf[8:16], uint64(e.TimestampNs))
	binary.LittleEndian.PutUint64(buf[16:24], e.SourceActorHash)
	binary.LittleEndian.PutUint64(buf[24:32], e.TargetActorHash)
	return buf
}

func HashDID(did string) uint64 {
	h := fnv.New64a()
	_, _ = h.Write([]byte(did))
	return h.Sum64()
}

