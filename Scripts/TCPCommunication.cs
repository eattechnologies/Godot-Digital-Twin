using Godot;
using System;
using System.Net.Sockets;
using System.Threading;

public partial class TCPCommunication : Node
{
	// TCP
	private TcpClient socketConnection;
	private NetworkStream stream;
	private Thread clientReceiveThread;

	// UI Elements
	[Export]
	private TextEdit serverIpAddressText, serverPortText;
	[Export]
	private Button connectButton, disconnectButton;
	[Export]
	public String serverIpAddress = "127.0.0.1";
	[Export]
	public int serverPort = 50003;
	private bool isConnected;
	private volatile bool closingByUser;

	[Export]
	private CommData commData;

	private void SetServerIpAddress() {serverIpAddress = serverIpAddressText.Text;}
	private void SetServerPort()
	{
		if (int.TryParse(serverPortText.Text, out int port)) serverPort = port;
	}


	private void ConnectToTcpServer()
	{
		if (isConnected)
			return;
		closingByUser = false;
		try
		{

			socketConnection = new TcpClient(serverIpAddress, serverPort);
			socketConnection.ReceiveBufferSize = 1024;

			clientReceiveThread = new Thread(new ThreadStart(ListenForData));
			clientReceiveThread.IsBackground = true;
			clientReceiveThread.Start();

			isConnected = true;
		}
		catch(Exception e)
		{
			isConnected = false;
			GD.Print($"TCP connect to {serverIpAddress}:{serverPort} failed: {e.Message}. Is the PLC application in Run?");
		}
	}

	private void CloseConnection()
	{
		if (!isConnected)
			return;
		closingByUser = true;
		stream?.Close();
		socketConnection?.Close();
		isConnected = false;
	}

	private void ListenForData()
	{
		try
		{
			while (true)
			{
				using (stream = socketConnection.GetStream())
				{
					int length;
					while ((length = stream.Read(commData.ReceiveBytes, 0, commData.ReceiveBytes.Length)) != 0)
					{
						stream.Flush();
					}
				}
			}

		} catch (Exception e)
		{
			isConnected = false;
			// Closing the socket on Disconnect aborts the blocking Read; that is expected
			if (!closingByUser)
				GD.Print(e);
		}
	}



	// Called when the node enters the scene tree for the first time.
	public override void _Ready()
	{
		
		serverIpAddressText.Text = serverIpAddress;
		serverPortText.Text = serverPort.ToString();
		ConnectToTcpServer();
	}

	// Called every frame. 'delta' is the elapsed time since the previous frame.
	public override void _Process(double delta)
	{
		connectButton.Visible = !isConnected;
		disconnectButton.Visible = isConnected;
	}
}
