from dataclasses import dataclass

BIT64_FAMILY = {1, 8, 7}
BIT32_FAMILY = {2, 6}
BIT8_FAMILY = {3, 9}

@dataclass
class ZonType:
    num: int
    name: str
    size: int = None

    def get_array_element_type(self) -> tuple[int, str]:
        match self.num:
            case 8: return 1, "int64"
            case 9: return 3, "bool"
            case 10: return 7, "double"
            case _: return 0, "UNKNOWN"

    def to_array_type(self) -> tuple[int, str]:
        match self.num:
            case 1: return 8, "int64[]"
            case 3: return 9, "bool[]"
            case 7: return 10, "double[]"
            case _: return 0, "UNKNOWN"

    def get_size_in_bytes(self) -> int:
        if self.num in BIT64_FAMILY: return 8
        if self.num in BIT32_FAMILY: return 4
        if self.num in BIT8_FAMILY: return 1
        return 8