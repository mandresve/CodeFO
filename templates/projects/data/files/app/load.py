"""The raw files in. They stay as they came: this module only reads."""
from pathlib import Path

import pandas as pd


class DataError(Exception):
    """Something wrong with the data or where it is. The message names the file and what is missing."""


def read_csv(path, columns):
    """Read one raw file: UTF-8, every cell a text, only the columns, in that order."""
    path = Path(path)
    if not path.is_file():
        raise DataError("no file " + str(path))
    table = pd.read_csv(path, dtype=str, keep_default_na=False, encoding="utf-8")
    missing = [column for column in columns if column not in table.columns]
    if missing:
        raise DataError("missing columns " + ", ".join(missing) + " in " + str(path))
    return table[columns]
