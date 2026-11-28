// ---- declaration ----
METHOD CheckHeader : BOOL
VAR_INPUT
	i_sHeader : STRING;
	i_abBytes : ARRAY [1..GVL_DigitalTwinConstants.ByteArraySize] OF BYTE;
END_VAR

VAR
	iIndex    : INT;
END_VAR

// ---- implementation ----
CheckHeader := TRUE;

FOR iIndex := 1 TO Standard.LEN(iq_stConfiguration.sDataHeader) DO
	IF i_sHeader[iIndex-1] <> i_abBytes[iIndex] THEN 
		CheckHeader := FALSE;
		RETURN;
	END_IF
END_FOR
