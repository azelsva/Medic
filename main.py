from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path

_prog_path = Path(__file__).resolve().parent / "03. SCRIPT" / "01_Program.py"
_spec = spec_from_file_location("geomedis_program", _prog_path)
assert _spec is not None and _spec.loader is not None
_mod = module_from_spec(_spec)
_spec.loader.exec_module(_mod)

app = _mod.app
