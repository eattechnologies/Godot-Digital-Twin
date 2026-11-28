// ---- declaration ----
TYPE ST_DigitalTwinTCPData :
STRUCT
	uiNumberOfVariablesToSend		:	UINT;
	arDataVariablesToSend			:	ARRAY [1..GVL_DigitalTwinConstants.MaxNumberOfVariablesToSend] OF REAL;
	uiNumberOfVariablesToReceive	:	UINT;
	arDataVariablesToReceive		:	ARRAY [1..GVL_DigitalTwinConstants.MaxNumberOfVariablesToReceive] OF REAL;
END_STRUCT
END_TYPE

