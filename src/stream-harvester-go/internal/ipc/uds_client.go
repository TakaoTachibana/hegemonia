package ipc

import (
	"fmt"
	"net"
	"sync"
	"time"
)

type UDSClient struct {
	socketPath string
	conn net.Conn
	mu sync.Mutex
}

func NewUDSClient(socketPath string) *UDSClient {
	return &UDSClient{socketPath: socketPath}
}

func (c *UDSClient) Connect() error {
	c.mu.Lock()
	defer c.mu.Unlock()

	conn, err := net.DialTimeout("unix", c.socketPath, 3*time.Second)
	if err != nil {
		return fmt.Errorf("failed to connect to UDS at %s: %w", c.socketPath, err)
	}
	c.conn = conn
	return nil
}

func (c *UDSClient) Send(packet []byte) error {
	c.mu.Lock()
	defer c.mu.Unlock()

	if c.conn == nil {
		return fmt.Errorf("connection is not established")
	}

	_, err := c.conn.Write(packet)
	if err != nil {
		_ = c.conn.Close()
		c.conn = nil
		return fmt.Errorf("UDS write error: %w", err)
	}
	return nil
}

func (c *UDSClient) Close() error {
	c.mu.Lock()
	defer c.mu.Unlock()

	if c.conn != nil {
		err := c.conn.Close()
		c.conn = nil
		return err
	}
	return nil
}

