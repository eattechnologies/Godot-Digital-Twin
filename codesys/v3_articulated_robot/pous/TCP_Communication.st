// ---- declaration ----
PROGRAM TCP_Communication
VAR
	fbDigitalTwinTCPCommunication		:	FB_DigitalTwinTCPCommunication;
	stDigitalTwinConfiguration			:	ST_DigitalTwinTCPConfiguration;
	stDigitalTwinData					:	ST_DigitalTwinTCPData;
	xInitializationDone					:	BOOL;
END_VAR

// ---- implementation ----
IF NOT xInitializationDone THEN
	stDigitalTwinConfiguration.sIpAddress			:=	'127.0.0.1';
    stDigitalTwinConfiguration.uiPort				:=	50003;
    stDigitalTwinConfiguration.sDataHeader			:=	'CRD';
    stDigitalTwinConfiguration.timSendDataTime		:=	T#10MS;
	xInitializationDone := TRUE;
END_IF

stDigitalTwinData.uiNumberOfVariablesToSend := 6;
stDigitalTwinData.arDataVariablesToSend[1] := GVL_ApplicationData.RobotJointPositions[1];
stDigitalTwinData.arDataVariablesToSend[2] := GVL_ApplicationData.RobotJointPositions[2];
stDigitalTwinData.arDataVariablesToSend[3] := GVL_ApplicationData.RobotJointPositions[3];
stDigitalTwinData.arDataVariablesToSend[4] := GVL_ApplicationData.RobotJointPositions[4];
stDigitalTwinData.arDataVariablesToSend[5] := GVL_ApplicationData.RobotJointPositions[5];
stDigitalTwinData.arDataVariablesToSend[6] := GVL_ApplicationData.RobotJointPositions[6];


fbDigitalTwinTCPCommunication(i_xEnable:= TRUE, i_xPickObject:= GVL_ApplicationData.xPickObject, iq_stConfiguration:= stDigitalTwinConfiguration, iq_stData:= stDigitalTwinData);

GVL_ApplicationData.xPresenceSensor := stDigitalTwinData.arDataVariablesToReceive[1] <> 0;
