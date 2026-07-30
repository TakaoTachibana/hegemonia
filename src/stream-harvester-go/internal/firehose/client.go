package firehose

import (
	"context"
	"encoding/json"
	"log"
	"time"

	"github.com/gorilla/websocket"
	"stream-harvester-go/internal/ipc"
	"stream-harvester-go/internal/packet"
)

const DefaultJetstreamURL = "wss://jetstream1.us-east.bsky.network/subscribe?wantedCollections=app.bsky.feed.repost&wantedCollections=app.bsky.feed.like"

type JetstreamEvent struct {
	Did string `json:"did"`
	TimeUs int64 `json:"time_us"`
	Kind string `json:"kind"`
	Commit *CommitData `json:"commit,omitempty"`
}

type CommitData struct {
	Collection string `json:"collection"`
	Operation string `json:"operation"`
	Record json.RawMessage `json:"record"`
}

type RepostRecord struct {
	Subject struct {
		Uri string `json:"uri"`
		Cid string `json:"cid"`
	} `json:"subject"`
}

type LikeRecord struct {
	Subject struct {
		Uri string `json:"uri"`
		Cid string `json:"cid"`
	} `json:"subject"`
}

type Subscriber struct {
	url string
	udsClient *ipc.UDSClient
}

func NewSubscriber(url string, udsClient *ipc.UDSClient) *Subscriber {
	return &Subscriber {
		url: url,
		udsClient: udsClient,
	}
}

func (s *Subscriber) Start(ctx context.Context) error {
	log.Printf("[Go Harvester] Connecting to Bluesky Jetstream: %s", s.url)

	conn, _, err := websocket.DefaultDialer.DialContext(ctx, s.url, nil)
	if err != nil {
		return err
	}
	defer conn.Close()

	log.Printf("[Go Harvester] Connected! Ingesting Firehose events...")

	for {
		select {
		case <-ctx.Done():
			return ctx.Err()
		default:
			_, message, err := conn.ReadMessage()
			if err != nil {
				log.Printf("[Go Harvester] Read error: %v", err)
				return err
			}

			var event JetstreamEvent
			if err := json.Unmarshal(message, &event); err != nil {
				continue
			}
			
			s.processEvent(&event)
		}
	}
}

func (s *Subscriber) processEvent(evt *JetstreamEvent) {
	if evt.Commit == nil || evt.Commit.Operation != "create" {
		return
	}

	var eventType packet.EventType
	var targetDID string

	switch evt.Commit.Collection {
	case "app.bsky.feed.repost":
		var rec RepostRecord
		if err := json.Unmarshal(evt.Commit.Record, &rec); err == nil {
			eventType = packet.EventTypeRepost
			targetDID = extractDIDFromURI(rec.Subject.Uri)
		}
	case "app.bsky.feed.like":
		var rec LikeRecord
		if err := json.Unmarshal(evt.Commit.Record, &rec); err == nil {
			eventType = packet.EventTypeLike
			targetDID = extractDIDFromURI(rec.Subject.Uri)
		}
	}

	if eventType == packet.EventTypeUnknown || targetDID == "" {
		return
	}

	pkt := packet.AttentionEvent {
		Magic: packet.MagicHeader,
		EventType: eventType,
		TimestampNs: time.Now().UnixNano(),
		SourceActorHash: packet.HashDID(evt.Did),
		TargetActorHash: packet.HashDID(targetDID),
	}

	encoded := pkt.Encode()

	if err := s.udsClient.Send(encoded); err != nil {
	}
}

func extractDIDFromURI(uri string) string {
	if len(uri) > 5 && uri[:5] == "at://" {
		rest := uri[5:]
		for i := 0; i < len(rest); i++ {
			if rest[i] == '/' {
				return rest[:i]
			}
		}
		return rest
	}
	return ""
}

