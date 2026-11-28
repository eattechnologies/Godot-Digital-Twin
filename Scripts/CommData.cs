using Godot;
using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Text;

// Holds the data exchanged with the PLC.
// Frames (both directions, little-endian):
//   "CRD" + N (1 byte) + N x REAL32   -> coordinates / variables
//   "EVT" + event id (1 byte)         -> PLC to Godot only (see GVL_DigitalTwinConstants.EventId*)
public partial class CommData : Node
{
	public const int EventPickObject = 1;
	public const int EventPlaceObject = 2;

	[Export]
	private String dataHeader = "CRD";
	[Export]
	private String eventHeader = "EVT";
	[Export]
	public byte[] ReceiveBytes = new byte[1024];

	[Export]
	public float[] ReceiveVariables = new float[64]; // size to whatever max variable count you expect

	public byte[] SendBytes = new byte[1024];

	[Export]
	public float[] SendVariables = new float[64]; // size to whatever max variable count you expect
	[Export]
	public int NumberOfSendVariables = 1;

	// Bytes of the CRD frame to send: header + count + variables
	public int SendLength => dataHeader.Length + 1 + NumberOfSendVariables * 4;

	private readonly List<EventSubscriber> eventSubscribers = new List<EventSubscriber>();
	private readonly ConcurrentQueue<int> pendingEvents = new ConcurrentQueue<int>();
	private readonly object parseLock = new object();
	private readonly byte[] streamBuffer = new byte[4096];
	private int streamCount = 0;

	// Called from the receive thread with whatever the socket delivered.
	// TCP is a byte stream: a read may hold several frames or part of one,
	// so frames are parsed out of an accumulating buffer.
	public void Feed(byte[] data, int length)
	{
		lock (parseLock)
		{
			if (length > streamBuffer.Length - streamCount)
				streamCount = 0; // overflow, resync on the next frame
			Buffer.BlockCopy(data, 0, streamBuffer, streamCount, length);
			streamCount += length;

			int pos = 0;
			while (true)
			{
				int frameSize = TryParseFrame(pos);
				if (frameSize == 0) break;                     // incomplete, wait for more bytes
				if (frameSize < 0) { pos++; continue; }        // garbage, resync one byte at a time
				pos += frameSize;
			}

			if (pos > 0)
			{
				streamCount -= pos;
				Buffer.BlockCopy(streamBuffer, pos, streamBuffer, 0, streamCount);
			}
		}
	}

	// Returns frame size when a frame was consumed, 0 if more bytes are needed, -1 if no header matches.
	private int TryParseFrame(int pos)
	{
		int available = streamCount - pos;

		if (HeaderAt(pos, dataHeader))
		{
			int countIndex = pos + dataHeader.Length;
			if (available < dataHeader.Length + 1) return 0;
			int n = streamBuffer[countIndex];
			if (n > ReceiveVariables.Length) return -1;
			int size = dataHeader.Length + 1 + n * 4;
			if (available < size) return 0;
			Buffer.BlockCopy(streamBuffer, countIndex + 1, ReceiveVariables, 0, n * 4);
			return size;
		}

		if (HeaderAt(pos, eventHeader))
		{
			int size = eventHeader.Length + 1;
			if (available < size) return 0;
			pendingEvents.Enqueue(streamBuffer[pos + eventHeader.Length]);
			return size;
		}

		// A partial header at the end of the buffer may still become a valid one
		if (available < Math.Max(dataHeader.Length, eventHeader.Length)
			&& (PartialHeaderAt(pos, dataHeader) || PartialHeaderAt(pos, eventHeader)))
			return 0;

		return -1;
	}

	private bool HeaderAt(int pos, String header)
	{
		if (streamCount - pos < header.Length) return false;
		for (int i = 0; i < header.Length; i++)
			if (streamBuffer[pos + i] != (byte)header[i]) return false;
		return true;
	}

	private bool PartialHeaderAt(int pos, String header)
	{
		int n = streamCount - pos;
		for (int i = 0; i < n; i++)
			if (streamBuffer[pos + i] != (byte)header[i]) return false;
		return true;
	}

	// Called every frame. 'delta' is the elapsed time since the previous frame.
	public override void _Process(double delta)
	{
		while (pendingEvents.TryDequeue(out int eventId))
		{
			GD.Print("Event Received " + eventId.ToString());
			foreach (EventSubscriber eventSubscriber in eventSubscribers)
				eventSubscriber.Notify(eventId);
		}

		AssemblySendBytes();
	}

	public void Subscribe(EventSubscriber eventSubscriber)
	{
		eventSubscribers.Add(eventSubscriber);
	}

	private void AssemblySendBytes()
	{
		for (int i = 0; i < dataHeader.Length; i++)
		{
			SendBytes[i] = (byte) dataHeader[i];
		}
		SendBytes[dataHeader.Length] = (byte) NumberOfSendVariables;
		Buffer.BlockCopy(SendVariables, 0, SendBytes, dataHeader.Length + 1, NumberOfSendVariables*4);
	}
}
