// ---- declaration ----
FUNCTION_BLOCK FB_DigitalTwinTCPCommunication
VAR_INPUT
	i_xEnable			:	BOOL;
	i_xPickObject		:	BOOL;
END_VAR
VAR_OUTPUT
END_VAR
VAR
	fbTcpServer			:	NBS.TCP_Server;
	fbTcpConnection		:	NBS.TCP_Connection;
	fbIpAddress			:	NBS.IPv4Address;
	fbSendDataClock		:	FB_Clock;
	fbReceiveDataClock  :	FB_Clock;
	xEnableConnection	:	BOOL;
	abSendData			:	ARRAY [1..GVL_DigitalTwinConstants.ByteArraySize] OF BYTE;
	udiSendDataSize		:	UDINT;
	abReceiveData		:	ARRAY [1..GVL_DigitalTwinConstants.ByteArraySize] OF BYTE;
	udiReceiveDataSize	:	UDINT;
	iIndex				:	INT;
	fbPickEdge			:	R_TRIG;
	fbPlaceEdge			:	F_TRIG;
END_VAR
VAR_IN_OUT
	iq_stConfiguration	:	ST_DigitalTwinTCPConfiguration;
	iq_stData			:	ST_DigitalTwinTCPData;
END_VAR

// ---- implementation ----
// Handle Socket Closed
IF fbTcpConnection._xSocketClosed THEN
	xEnableConnection := FALSE;
ELSIF i_xEnable THEN
	xEnableConnection := TRUE;
ELSE
	xEnableConnection := FALSE;
END_IF

// Ip Address Assignment
IF fbIpAddress.ipAddress <> iq_stConfiguration.sIpAddress THEN
	fbIpAddress.SetInitialValue(ipAddress := iq_stConfiguration.sIpAddress);
END_IF

//** TCP FB Calls **//
fbTcpServer(
	xEnable:= i_xEnable, 
	itfIPAddress:= fbIpAddress, 
	uiPort:= iq_stConfiguration.uiPort);
	
fbTcpConnection(
	xEnable:= xEnableConnection, 
	itfServer:= fbTcpServer);	
	
//** FB Clock Call **//
fbSendDataClock(Enable:= i_xEnable, Clock:= iq_stConfiguration.timSendDataTime, Q=> );
fbReceiveDataClock(Enable:= i_xEnable, Clock:= iq_stConfiguration.timReceiveDataTime, Q=> );

//** Send Data to the Connected Client **//
IF fbTcpConnection.xActive AND fbSendDataClock.Q THEN
	BuildSendData();
	fbTcpConnection.Write(pData := ADR(abSendData), udiSize := udiSendDataSize);
END_IF

//** Receive data from the Connected Client
IF fbTcpConnection.xActive AND fbReceiveDataClock.Q THEN
	fbTcpConnection.Read(pData:= ADR(abReceiveData), udiSize:= SIZEOF(abReceiveData), udiCount=> udiReceiveDataSize);
	IF udiReceiveDataSize <> 0 AND THIS^.CheckHeader(i_sHeader := iq_stConfiguration.sDataHeader, i_abBytes := abReceiveData) THEN 
		MEMUtils.MemCpy(ADR(iq_stData.arDataVariablesToReceive[1]), ADR(abReceiveData[Standard.LEN(iq_stConfiguration.sDataHeader) + 2]), abReceiveData[Standard.LEN(iq_stConfiguration.sDataHeader) + 1]*4);
	END_IF
END_IF

//** Send Events (pick on rising edge, place on falling edge) **//
fbPickEdge(CLK := i_xPickObject);
fbPlaceEdge(CLK := i_xPickObject);
IF fbTcpConnection.xActive THEN
	IF fbPickEdge.Q THEN
		THIS^.SendEvent(i_usiEventId := GVL_DigitalTwinConstants.EventIdPickObject);
	ELSIF fbPlaceEdge.Q THEN
		THIS^.SendEvent(i_usiEventId := GVL_DigitalTwinConstants.EventIdPlaceObject);
	END_IF
END_IF

