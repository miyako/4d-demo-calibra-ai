// CalibraCertificate
// Turns an issued certificate into its printed form. Reads only: the certificate and its
// snapshot are never changed by printing.

Class constructor

// Lines and rows for the Certificate form, built from the frozen snapshot.
Function formData($certificate : cs.CertificatesEntity) : Object
	var $s : Object
	var $rows : Collection
	var $p : Object
	var $data : Object
	$s:=$certificate.snapshot
	$rows:=New collection
	For each ($p; $s.points)
		$rows.push({pointNo: String($p.pointNo); nominal: String($p.nominal; "###0.0000"); reading: String($p.reading; "###0.0000"); error: String($p.error; "+0.0000;-0.0000"); expandedU: String($p.expandedUncertainty; "0.0000"); standard: $p.standard; decision: $p.decision})
	End for each
	$data:={}
	$data.certNumber:=$certificate.certNumber
	$data.issuedLine:="Issued "+String($certificate.issuedOn; "yyyy-MM-dd")+"   ·   Procedure revision "+String($certificate.revision)
	$data.customerLine:="Customer: "+$s.customer
	$data.instrumentLine:="Instrument: "+$s.instrument+"   "+$s.manufacturer+" "+$s.model
	$data.specLine:="Range 0 to "+String($s.rangeMax)+" "+$s.unit+"   ·   Resolution "+String($s.resolution)+" "+$s.unit+"   ·   Tolerance ±"+String($s.tolerance)+" "+$s.unit
	$data.jobLine:="Job: "+$s.jobNumber+"   ·   Technician: "+$s.technician
	$data.procedureLine:="Procedure: "+$s.procedure+" "+$s.procedureTitle
	$data.conditionsLine:="Calibrated on "+$s.calibratedOn+"   ·   Ambient "+String($s.ambientTemp)+" °C   ·   Coverage factor k = "+String($s.coverageFactor)
	$data.outcomeLine:="Overall result: "+Uppercase($s.overall)
	$data.footerLine:=$certificate.certNumber+"   ·   Calibra demonstration"
	$data.points:=$rows
	return $data

// Prints one certificate to <folder>/<certNumber>.pdf through the Certificate printer form.
// Printing is asynchronous, so the file is polled until it has content (or the wait ends).
// Returns {success; path; bytes; errors}.
Function writePDF($certificate : cs.CertificatesEntity; $folder : 4D.Folder) : Object
	var $result : Object:={success: False; path: ""; bytes: 0; errors: []}
	var $file : 4D.File
	var $data : Object
	var $height : Integer
	var $tries : Integer
	If ($certificate.snapshot=Null)
		$result.errors.push("Certificate "+$certificate.certNumber+" has no snapshot to print.")
		return $result
	End if
	$folder.create()
	$file:=$folder.file($certificate.certNumber+".pdf")
	If ($file.exists)
		$file.delete()
	End if
	$data:=This.formData($certificate)
	SET PRINT OPTION(Destination option; 3; $file.platformPath)
	OPEN PRINTING JOB
	$height:=Print form("Certificate"; $data)
	CLOSE PRINTING JOB
	$tries:=0
	Repeat
		DELAY PROCESS(Current process; 6)
		$tries+=1
	Until (($file.exists && ($file.size>0)) || ($tries>=200))
	If ($file.exists && ($file.size>0))
		$result.success:=True
		$result.path:=$file.path
		$result.bytes:=$file.size
	Else
		$result.errors.push("No PDF was written for "+$certificate.certNumber+".")
	End if
	return $result
