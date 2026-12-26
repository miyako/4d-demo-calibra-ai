// InstrumentsEntity

Class extends Entity

// True when the instrument's next calibration date has passed.
Function get isOverdue() : Boolean
	If (This.nextDue=Null)
		return False
	End if
	return (This.nextDue<Current date)
