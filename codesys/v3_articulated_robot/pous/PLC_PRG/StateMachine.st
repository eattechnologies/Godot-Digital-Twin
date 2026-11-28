// ---- declaration ----

// ---- implementation ----
CASE uiState OF
	0:
		IF xStart THEN 
			uiState := 10;
		END_IF
	
	10:
		fbGroupPower.Enable := TRUE;
		fbGroupPower.bRegulatorOn := TRUE;
		fbGroupPower.bDriveStart := TRUE;
		IF fbGroupPower.Status THEN
			uiState := 20;
		END_IF
	
	
	20:
		fbGroupEnable.Execute := TRUE;
		IF fbGroupEnable.Done THEN
			fbGroupEnable.Execute := FALSE;
			uiState := 25;			
		END_IF
	
	25:
		fbMoveDirectAbsolute2.TransitionMode := MC_TRANSITION_MODE.TMCornerDistance;
		fbMoveDirectAbsolute2.TransitionParameter[0] := lrTransitionZone;
		fbMoveDirectAbsolute2.BufferMode := MC_BUFFER_MODE.Aborting;	
		xStartMoveDirectAbsolute2 := TRUE;
		IF fbMoveDirectAbsolute2.Done THEN
			uiState := 40;						
		END_IF
	
	30:
		fbMoveLinearAbsolute2.TransitionMode := MC_TRANSITION_MODE.TMCornerDistance;
		fbMoveLinearAbsolute2.TransitionParameter[0] := lrTransitionZone;
		fbMoveLinearAbsolute2.BufferMode := MC_BUFFER_MODE.Aborting;	
		xStartMoveLinearAbsolute2 := TRUE;
		IF fbMoveLinearAbsolute2.Busy THEN
			uiState := 40;						
		END_IF
	
	40:
		fbMoveDirectAbsolute3.TransitionMode := MC_TRANSITION_MODE.TMCornerDistance;
		fbMoveDirectAbsolute3.TransitionParameter[0] := lrTransitionZone;
		fbMoveDirectAbsolute3.BufferMode := MC_BUFFER_MODE.BlendingPrevious;	
		xStartMoveDirectAbsolute3 := TRUE;
		IF fbMoveDirectAbsolute3.Done AND GVL_ApplicationData.xPresenceSensor THEN
			uiState := 50;						
		END_IF
	
	50:
		fbMoveLinearAbsolute4.TransitionMode := MC_TRANSITION_MODE.TMCornerDistance;
		fbMoveLinearAbsolute4.TransitionParameter[0] := lrTransitionZone;
		fbMoveLinearAbsolute4.BufferMode := MC_BUFFER_MODE.BlendingPrevious;	
		xStartMoveLinearAbsolute4 := TRUE;
		IF fbMoveLinearAbsolute4.Done THEN
			GVL_ApplicationData.xPickObject := TRUE;
			xStartMoveLinearAbsolute1 := FALSE;
			xStartMoveLinearAbsolute2 := FALSE;
			xStartMoveLinearAbsolute3 := FALSE;
			xStartMoveLinearAbsolute4 := FALSE;
			xStartMoveDirectAbsolute2 := FALSE;
			xStartMoveDirectAbsolute3 := FALSE;
			uiState := 60;						
		END_IF
		
	60:
		fbMoveLinearAbsolute3.TransitionMode := MC_TRANSITION_MODE.TMCornerDistance;
		fbMoveLinearAbsolute3.TransitionParameter[0] := lrTransitionZone;
		fbMoveLinearAbsolute3.BufferMode := MC_BUFFER_MODE.BlendingPrevious;	
		xStartMoveLinearAbsolute3 := TRUE;
		IF fbMoveLinearAbsolute3.Busy THEN
			uiState := 70;						
		END_IF
	70:
		fbMoveDirectAbsolute2.TransitionMode := MC_TRANSITION_MODE.TMCornerDistance;
		fbMoveDirectAbsolute2.TransitionParameter[0] := lrTransitionZone;
		fbMoveDirectAbsolute2.BufferMode := MC_BUFFER_MODE.BlendingPrevious;	
		xStartMoveDirectAbsolute2 := TRUE;
		IF fbMoveDirectAbsolute2.Busy THEN
			uiState := 80;						
		END_IF
	80:
		fbMoveLinearAbsolute1.TransitionMode := MC_TRANSITION_MODE.TMCornerDistance;
		fbMoveLinearAbsolute1.TransitionParameter[0] := lrTransitionZone;
		fbMoveLinearAbsolute1.BufferMode := MC_BUFFER_MODE.BlendingPrevious;	
		xStartMoveLinearAbsolute1 := TRUE;
		IF fbMoveLinearAbsolute1.Done THEN
			GVL_ApplicationData.xPickObject := FALSE;
			xStartMoveLinearAbsolute1 := FALSE;
			xStartMoveLinearAbsolute2 := FALSE;
			xStartMoveLinearAbsolute3 := FALSE;
			xStartMoveLinearAbsolute4 := FALSE;
			xStartMoveDirectAbsolute2 := FALSE;
			xStartMoveDirectAbsolute3 := FALSE;
			uiState := 30;						
		END_IF
		
		
	
END_CASE
