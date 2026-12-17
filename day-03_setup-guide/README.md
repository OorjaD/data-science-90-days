# Day 3 · Quick setup: VS Code + Python + a virtual environment

About 15 minutes. After this you can run Python and notebooks, and every project gets its own clean set of packages.

## 1. Install the tools
| Tool | Get it | Check it worked |
|---|---|---|
| **VS Code** | https://code.visualstudio.com | open it |
| **Python 3** | https://www.python.org/downloads/ (Windows: tick **"Add python.exe to PATH"**) | Mac/Linux: `python3 --version` · Windows: `python --version` |
| **Git** (for step 8) | https://git-scm.com/downloads | `git --version` |

## 2. Add two VS Code extensions
Open the Extensions panel (`Cmd/Ctrl + Shift + X`) and install **Python** and **Jupyter** (both by Microsoft).

## 3. Make a project folder and open it in VS Code
```bash
mkdir my-project
cd my-project
code .        # opens VS Code here (if "code" isn't found: Cmd/Ctrl+Shift+P → "Shell Command: Install 'code' command in PATH")
```
Or simply: VS Code → File → Open Folder.

## 4. Create the virtual environment (one per project)
```bash
python3 -m venv .venv          # Windows: python -m venv .venv
```
Activate it:
```bash
source .venv/bin/activate      # Mac / Linux
.venv\Scripts\Activate.ps1     # Windows PowerShell
.venv\Scripts\activate.bat     # Windows cmd
```
Your prompt now starts with `(.venv)`. That means it's on.
*Windows PowerShell says scripts are disabled?* Run once: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`

## 5. Tell VS Code to use it
`Cmd/Ctrl + Shift + P` → **Python: Select Interpreter** → pick the one inside `.venv`.

## 6. Install the basics
```bash
pip install jupyter pandas numpy matplotlib
python -c "import pandas; print(pandas.__version__)"     # prints a version = it works
```

## 7. Freeze your packages so it runs anywhere
```bash
pip freeze > requirements.txt
# anyone (or future you) can rebuild the same setup with:
pip install -r requirements.txt
```

## 8. Git + GitHub: your notes and code live here
```bash
git init
echo ".venv/" > .gitignore        # never commit the environment itself
git add .
git commit -m "day 1: project setup"
```
Then create an empty repo on github.com and follow the two commands it shows (`git remote add origin ...` and `git push -u origin main`).

## 9. Test it
Create `hello.py` with `print("environment: done")` and run `python hello.py`. For a notebook: new file `test.ipynb` → pick the `.venv` kernel → run a cell.

Or copy [`check_setup.py`](check_setup.py) into your project and run it. It tells you if Python, the virtual environment and git are all set.

## Common problems
| Problem | Fix |
|---|---|
| `python: command not found` | Use `python3` (Mac/Linux). On Windows re-run the installer and tick "Add to PATH". |
| `pip: command not found` | Activate the venv first (step 4), or use `python3 -m pip install ...`. |
| Notebook can't import pandas | Wrong kernel: pick the `.venv` interpreter/kernel (step 5). |
| Installed packages "disappear" | You opened a new terminal and the venv isn't active. Activate it again (step 4). |

Next: SQL practice with FIFA data → [`../day-04_sql-basics/README.md`](../day-04_sql-basics/README.md).
