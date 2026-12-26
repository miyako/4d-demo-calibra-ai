// persistenceCheck (tool4d startup method, no interface).
// Run on the data file left by an earlier run, in a new process. It proves that business
// data survived close and reopen, and that the seed does not duplicate on a second start.
// Writes docs/evidence/persistence-results.json beside Project/ and quits.

var $before : Object
var $seed : Object
var $cert : cs.CertificatesEntity
var $job : cs.CalibrationsEntity
var $report : Object

$before:=cs.CalibraSeed.new().counts()
$seed:=cs.CalibraSeed.new().run()
$job:=ds.Calibrations.query("jobNumber = :1"; "JOB-2026-0412").first()
$cert:=ds.Certificates.query("certNumber = :1"; "CAL-2026-0004").first()

$report:={counts: $before; seedSecondStart: {seeded: $seed.seeded; reason: $seed.reason; countsAfter: $seed.counts}; job0412Status: $job.status; certificate0004Present: ($cert#Null); certificate0004Job: ($cert#Null) ? $cert.calibration.jobNumber : ""; countsUnchanged: (JSON Stringify($before)=JSON Stringify($seed.counts)); checkedAt: String(Current date; ISO date)+" "+String(Current time; HH MM SS)}
Folder("/PACKAGE/docs/evidence").create()
File("/PACKAGE/docs/evidence/persistence-results.json"; fk posix path).setText(JSON Stringify($report; *))
QUIT 4D
