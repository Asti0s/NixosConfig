{
  lib,
  python3Packages,
  fetchPypi,
}:
python3Packages.buildPythonApplication rec {
  pname = "freehand";
  version = "0.1.5";
  pyproject = true;

  src = fetchPypi {
    pname = "freehand_ai";
    inherit version;
    hash = "sha256-9WF6mzpYEI8ZFKGKYbIoFOuwxP83rvl1MxVtgepogDc=";
  };

  build-system = [python3Packages.setuptools];

  dependencies = with python3Packages; [
    prompt-toolkit
    rich
    pillow
  ];

  pythonRemoveDeps = ["anthropic"];

  pythonImportsCheck = ["freehand"];

  meta = {
    description = "An agent harness that leaves the decisions to the model";
    homepage = "https://github.com/microsoft/FreeHand";
    changelog = "https://github.com/microsoft/FreeHand/blob/main/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "freehand";
    platforms = lib.platforms.unix;
  };
}
