#!/bin/bash
function exists_in_list() {
	# mask the user given inputs
    LIST=$1
    DELIMITER=$2
    VALUE=$3
	# replace delimiter by whitespaces
    LIST_WHITESPACES=`echo $LIST | tr "$DELIMITER" " "`
	# iterate threw the list to check for given Version 
    for x in $LIST_WHITESPACES; do
        if [ "$x" = "$VALUE" ]; then
			# return 0 if version was found
            return 0
        fi
    done
	# return 1 if version was not found
    return 1
}


echo --------------------------------
echo Installation started
echo File path: ~/program_files
echo --------------------------------

echo --------------------------------
echo Checking Operating System
echo --------------------------------
if [ -f /etc/os-release ]; then
    . /etc/os-release
    if [[ "$ID" == "ubuntu" || "$ID" == "debian" ]]; then
        echo "OS Detected: Ubuntu/Debian ($PRETTY_NAME)"
        if ! command -v dot &> /dev/null; then
            echo "Note: Graphviz (dot) not found. It may be required by the 'graphviz' Python package."
            echo "You can install it by running: sudo apt-get install graphviz"
        fi
        if ! command -v pg_config &> /dev/null; then
            echo "Note: pg_config not found. It is required to build the 'psycopg2' Python package."
            echo "You can install it by running: sudo apt-get install libpq-dev python3-dev gcc"
        fi
    elif [[ "$ID" == "fedora" ]]; then
        echo "OS Detected: Fedora ($PRETTY_NAME)"
        if ! command -v dot &> /dev/null; then
            echo "Note: Graphviz (dot) not found. It may be required by the 'graphviz' Python package."
            echo "You can install it by running: sudo dnf install graphviz"
        fi
        if ! command -v pg_config &> /dev/null; then
            echo "Note: pg_config not found. It is required to build the 'psycopg2' Python package."
            echo "You can install it by running: sudo dnf install libpq-devel python3-devel gcc"
        fi
    else
        echo "OS Detected: $PRETTY_NAME"
    fi
else
    echo "Could not detect OS."
fi

# Ensure uv is installed
if ! command -v uv &> /dev/null; then
    echo --------------------------------
    echo Installing uv...
    echo --------------------------------
    curl -LsSf https://astral.sh/uv/install.sh | sh
    source $HOME/.local/bin/env
else
    echo "uv is already installed."
fi

echo ---------------------------------------------
echo Finding suitable Python version
echo ---------------------------------------------
# Check for Python 3.11, 3.10, 3.9 in order of preference
PYVERSION=""
for v in "3.11" "3.10" "3.9"; do
    if command -v python$v &> /dev/null; then
        PYVERSION=$v
        echo "Found Python $PYVERSION on system."
        break
    fi
done

if [ -z "$PYVERSION" ]; then
    echo "No suitable Python version (3.9, 3.10, 3.11) found on the system."
    echo "uv will automatically download Python 3.11 for the virtual environment."
    PYVERSION="3.11"
fi


cd "$(pwd)"
cd ..

echo ---------------------------------------------
echo Create virtual environment with uv
echo ---------------------------------------------
uv python install $PYVERSION
uv venv --python $PYVERSION venv
. venv/bin/activate

echo ---------------------------------------------
echo Download and install required python packages with uv
echo ---------------------------------------------

uv pip install -r ./requirements.txt

echo ----------------------
echo Installation completed
echo ----------------------
uv run streamlit run "program_files/GUI_st/1_Main_Application.py"

exit

