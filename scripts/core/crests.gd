class_name Crests
extends RefCounted
## Seit 3.12.0: Wappen der Truppe (N10). Rein kosmetisch; gewählt in der Ehrenhalle oder in der Truppe,
## gespeichert in der Metaebene (gilt für alle Karrieren). Gezeichnet wird in scripts/ui/crest_draw.gd.
## Kein UI-Code.

## id: [Name, Grundfarbe, Farbe des Zeichens, Zeichen]
const CRESTS := {
	"maras": ["Maras Stern", "1f3a5f", "f2c14e", "star"],
	"falke": ["Aschefalke", "3a3f45", "f08a3c", "wings"],
	"hesper": ["Hesper-Garde", "2d5a3d", "f4f1e8", "cross"],
	"voss": ["Voss-Zahnrad", "4a3524", "d9a066", "gear"],
	"sturm": ["Sturmblitz", "1b1d22", "ffd23f", "bolt"],
	"winkel": ["Eiserner Winkel", "5b6670", "d64545", "chevron"],
	"ernte": ["Eiserne Ernte", "5c1f2a", "e8c26a", "band"],
	"ring": ["Stählerner Ring", "17263f", "c9d3dd", "ring"],
}
const ORDER := ["maras", "falke", "hesper", "voss", "sturm", "winkel", "ernte", "ring"]
const DEFAULT := "maras"


static func valid(id: String) -> String:
	return id if CRESTS.has(id) else DEFAULT


static func crest_name(id: String) -> String:
	return String(CRESTS[valid(id)][0])
