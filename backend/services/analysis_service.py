import re

class AnalysisService:
    def __init__(self):
        self.filler_words = [
            # Indonesian
            "anu", "apa namanya", "ehm", "em", "eng", "hmmm", "kayak", "mungkin", 
            "nah", "nggak tau", "oh", "oke", "sebenarnya", "sih", "si", "ya", "yang", 
            "aaaa", "eeee",
            # English (Common in mixed speech)
            "uh", "um", "like", "you know", "actually", "basically", "literally", "so"
        ]

    def count_filler_words(self, text: str) -> int:
        if not text:
            return 0
        
        count = 0
        text_lower = text.lower()
        words = re.findall(r'\b\w+\b', text_lower)
        
        for word in words:
            if word in self.filler_words:
                count += 1
                
        return count

analysis_service = AnalysisService()
