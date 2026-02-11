# Test file to verify italic highlighting in Neovim
# Comments should be italic
import sys
from typing import List, Dict

def calculate_sum(numbers: List[int]) -> int:
    """Calculate the sum of numbers."""
    total = 0
    for num in numbers:
        if num > 0:
            total += num
        else:
            continue
    return total

class DataProcessor:
    """A class for processing data."""

    def __init__(self, data: Dict[str, int]):
        self.data = data

    def process(self) -> None:
        """Process the data."""
        for key, value in self.data.items():
            print(f"{key}: {value}")

if __name__ == "__main__":
    # This is a comment - should be italic
    result = calculate_sum([1, 2, 3, 4, 5])
    print(result)
