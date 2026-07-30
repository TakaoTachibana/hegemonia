package main

import (
	"context"
	"log"
	"os"
	"os/signal"
	"syscall"

	"stream-harvester-go/internal/firehose"
	"stream-harvester-go/internal/ipc"
)

const DefaultSocketPath = "/tmp/hegemonia.sock"

func main() {
	socketPath := getEnv("HEGEMONIA_SOCKET_PATH", DefaultSocketPath)

	udsClient := ipc.NewUDSClient(socketPath)
	if err := udsClient.Connect(); err != nil {
		log.Printf("[Go Harvester] Warning: Initial UDS connection failed (%v). Will try sending when C# connects", err)
	} else {
		log.Printf("[Go Harvester] Connected to UDS  Socket at %s", socketPath)
	}
	defer udsClient.Close()

	subscriber := firehose.NewSubscriber(firehose.DefaultJetstreamURL, udsClient)

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	if err := subscriber.Start(ctx); err != nil && err != context.Canceled {
		log.Fatalf("[Go Harvester] Fatal error in Firehose subscriber: %v", err)
	}
	
	log.Println("[Go Harvester] Shutdonw complete.")
}

func getEnv(key, fallback string) string {
	if val, ok := os.LookupEnv(key); ok {
		return val
	}
	return fallback
}

