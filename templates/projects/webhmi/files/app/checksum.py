"""The sum at the end of every line (docs/PROTOCOL.md)."""
from typing import Optional


def checksum(body: str) -> str:
    """The XOR of every character, as two capital hexadecimal digits."""
    total = 0
    for byte in body.encode("ascii"):
        total ^= byte
    return "%02X" % total


def with_sum(body: str) -> str:
    return body + "*" + checksum(body)


def body_of(line: str) -> Optional[str]:
    """The body of a line whose sum is right, else None."""
    body, star, digits = line.rstrip("\r\n").rpartition("*")
    if not star or not line.isascii() or digits != checksum(body):
        return None
    return body
