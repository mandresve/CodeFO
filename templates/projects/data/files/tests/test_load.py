import pandas as pd
import pytest

from app import load


def write(path, text):
    path.write_text(text, encoding="utf-8")
    return path


def test_reads_only_the_columns_in_order(tmp_path):
    path = write(tmp_path / "café.csv", "value,group,date\n1,café,2026-01-01\n2,tea,2026-01-02\n")
    table = load.read_csv(path, ["date", "group", "value"])
    assert list(table.columns) == ["date", "group", "value"]
    assert table["group"].tolist() == ["café", "tea"]
    assert table["value"].tolist() == ["1", "2"]


def test_missing_file_names_the_file(tmp_path):
    with pytest.raises(load.DataError, match="café.csv"):
        load.read_csv(tmp_path / "café.csv", ["date"])


def test_missing_columns_name_them(tmp_path):
    path = write(tmp_path / "a.csv", "group\ncafé\n")
    with pytest.raises(load.DataError, match="date, value"):
        load.read_csv(path, ["date", "group", "value"])
