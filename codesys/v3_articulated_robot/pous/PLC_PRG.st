// ---- declaration ----
PROGRAM PLC_PRG
VAR
	xStart						:	BOOL;
	uiState						:	UINT;	
	xProductSensor				:	BOOL;

	fbGroupEnable				:	MC_GroupEnable;
	fbGroupPower				:	SMC_GroupPower;
	eSmcMovementType			:	SMC_PTP_MOVEMENT_TYPE;
	eCoordSystem				:	SMC_COORD_SYSTEM	:=	SMC_COORD_SYSTEM.WCS;
	fbMoveOut					:	MC_MoveDirectAbsolute;
	xStartMoveOut				:	BOOL;
	stMoveOutTarget				:	SMC_POS_REF;
	fbMoveLinearAbsolute1		:	MC_MoveLinearAbsolute;
	xStartMoveLinearAbsolute1	:	BOOL;
	stPosTarget1				:	SMC_POS_REF;
	fbMoveLinearAbsolute2		:	MC_MoveLinearAbsolute;
	xStartMoveLinearAbsolute2	:	BOOL;
	fbMoveDirectAbsolute2		:	MC_MoveDirectAbsolute;
	xStartMoveDirectAbsolute2	:	BOOL;
	stPosTarget2				:	SMC_POS_REF;
	fbMoveLinearAbsolute3		:	MC_MoveLinearAbsolute;
	xStartMoveLinearAbsolute3	:	BOOL;
	fbMoveDirectAbsolute3		:	MC_MoveDirectAbsolute;
	xStartMoveDirectAbsolute3	:	BOOL;
	stPosTarget3				:	SMC_POS_REF;
	fbMoveLinearAbsolute4		:	MC_MoveLinearAbsolute;
	xStartMoveLinearAbsolute4	:	BOOL;
	stPosTarget4				:	SMC_POS_REF;
	fbReadActualPosition		:	MC_GroupReadActualPosition;
	fbReadActualVelocity		:	MC_GroupReadActualVelocity;
	lrVelocity					:	LREAL	:=	500.0;	
	lrAcceleration				:	LREAL	:=	1000.0;	
	lrDeceleration				:	LREAL	:=	1000.0;	
	lrJerk						:	LREAL	:=	10000.0;	
	lrTransitionZone			:	LREAL	:=	100.0;
END_VAR
// ---- implementation ----




StateMachine();
MotionCall();


GVL_ApplicationData.RobotJointPositions[1] := LREAL_TO_REAL(Axis_A1.fActPosition);
GVL_ApplicationData.RobotJointPositions[2] := LREAL_TO_REAL(Axis_A2.fActPosition);
GVL_ApplicationData.RobotJointPositions[3] := LREAL_TO_REAL(Axis_A3.fActPosition);
GVL_ApplicationData.RobotJointPositions[4] := LREAL_TO_REAL(Axis_A4.fActPosition);
GVL_ApplicationData.RobotJointPositions[5] := LREAL_TO_REAL(Axis_A5.fActPosition);
GVL_ApplicationData.RobotJointPositions[6] := LREAL_TO_REAL(Axis_A6.fActPosition);
