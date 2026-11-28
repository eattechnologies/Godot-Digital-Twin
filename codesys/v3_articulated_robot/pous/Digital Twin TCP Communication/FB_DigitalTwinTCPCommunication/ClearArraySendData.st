// ---- declaration ----
METHOD ClearArraySendData

// ---- implementation ----
//** Zero the whole send buffer **//
FOR iIndex := 1 TO GVL_DigitalTwinConstants.ByteArraySize DO
	abSendData[iIndex] := 0;
END_FOR

