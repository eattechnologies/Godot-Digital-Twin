// ---- declaration ----

// ---- implementation ----

//** Build the Header **//
FOR iIndex := 1 TO Standard.LEN(iq_stConfiguration.sDataHeader) DO
	abSendData[iIndex] := iq_stConfiguration.sDataHeader[iIndex-1];
END_FOR

//** Number of Variables - Byte **//
abSendData[Standard.LEN(iq_stConfiguration.sDataHeader) + 1] := UINT_TO_BYTE(iq_stData.uiNumberOfVariablesToSend);

//** Setting of Buffer and Buffer Size
MEMUtils.MemCpy(ADR(abSendData[Standard.LEN(iq_stConfiguration.sDataHeader) + 2])	,ADR(iq_stData.arDataVariablesToSend[1]),	iq_stData.uiNumberOfVariablesToSend*4);
udiSendDataSize := INT_TO_UDINT(Standard.LEN(iq_stConfiguration.sDataHeader)) + 1 + iq_stData.uiNumberOfVariablesToSend*4;
