// ---- declaration ----
METHOD SendEvent
VAR_INPUT
	i_usiEventId	:	USINT;
END_VAR
VAR
	iHeaderLength	:	INT;
END_VAR

// ---- implementation ----
//** Event frame: header + event id (1 byte) **//
THIS^.ClearArraySendData();
iHeaderLength := Standard.LEN(iq_stConfiguration.sEventHeader);

FOR iIndex := 1 TO iHeaderLength DO
	abSendData[iIndex] := iq_stConfiguration.sEventHeader[iIndex-1];
END_FOR

abSendData[iHeaderLength + 1] := i_usiEventId;
udiSendDataSize := INT_TO_UDINT(iHeaderLength) + 1;
fbTcpConnection.Write(pData := ADR(abSendData), udiSize := udiSendDataSize);

