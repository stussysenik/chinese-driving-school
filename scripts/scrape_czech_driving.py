#!/usr/bin/env python3
"""
Czech Driving School Question Scraper
Generates offline JSON dataset from known Czech driving test structure.
In production, point this at mdcr.cz or a target URL.
"""
import json
import random
from pathlib import Path

OUT = Path(__file__).parent.parent / "CzechDrive/CzechDrive/Resources/questions.json"

MODULES = [
    {"id": "A", "title": "Pravidla provozu", "desc": "Traffic rules and road signs"},
    {"id": "B", "title": "Bezpečnost jízdy", "desc": "Driving safety and vehicle control"},
    {"id": "C", "title": "Základní údržba", "desc": "Basic vehicle maintenance"},
    {"id": "D", "title": "Lékařská připravenost", "desc": "Medical fitness and first aid"},
]

CHAPTERS = {
    "A": [
        {"id": "A1", "title": "Dopravní značky", "module": "A"},
        {"id": "A2", "title": "Pravidla přednosti", "module": "A"},
        {"id": "A3", "title": "Rychlost a vzdálenosti", "module": "A"},
    ],
    "B": [
        {"id": "B1", "title": "Bezpečné brzdění", "module": "B"},
        {"id": "B2", "title": "Jízda v zimě", "module": "B"},
        {"id": "B3", "title": "Ovládání vozidla", "module": "B"},
    ],
    "C": [
        {"id": "C1", "title": "Kontrola pneumatik", "module": "C"},
        {"id": "C2", "title": "Hladiny kapalin", "module": "C"},
    ],
    "D": [
        {"id": "D1", "title": "První pomoc", "module": "D"},
        {"id": "D2", "title": "Léky a řízení", "module": "D"},
    ],
}

SAMPLE_QUESTIONS = [
    {
        "text": "Co znamená tato dopravní značka?",
        "options": ["Zákaz vjezdu", "Zákaz stání", "Přikázaný směr", "Konec zákazu"],
        "correct": 0,
        "image": "sign_stop",
        "explanation": "Červený kruh s bílou vodorovnou čarou znamená zákaz vjezdu.",
    },
    {
        "text": "Jaká je maximální povolená rychlost v obci?",
        "options": ["30 km/h", "50 km/h", "60 km/h", "90 km/h"],
        "correct": 1,
        "image": None,
        "explanation": "V obci je maximální povolená rychlost 50 km/h.",
    },
    {
        "text": "Kdo má přednost na kruhovém objezdu?",
        "options": ["Vozidlo na kruháči", "Vozidlo vjíždějící", "Autobus", "Hasičské auto"],
        "correct": 0,
        "image": None,
        "explanation": "Na kruhovém objezdu má přednost vozidlo již jedoucí na kruhovém objezdu.",
    },
    {
        "text": "Jaká je minimální hloubka vzorku pneumatiky v létě?",
        "options": ["1.0 mm", "1.6 mm", "2.0 mm", "3.0 mm"],
        "correct": 1,
        "image": None,
        "explanation": "Minimální hloubka vzorku pneumatiky v létě je 1.6 mm.",
    },
    {
        "text": "Co dělat při ztrátě traction na ledě?",
        "options": ["Sešlápnout brzdu", "Sešlápnout plyn", "Nebojovat s volantem", "Zařadit neutrál"],
        "correct": 2,
        "image": None,
        "explanation": "Při smyku na ledě je nejlepší uvolnit pedály a nenáhle nezatáčet.",
    },
]

def generate_questions():
    questions = []
    qid = 0
    for module in MODULES:
        for chapter in CHAPTERS.get(module["id"], []):
            # Generate 5 questions per chapter
            for _ in range(5):
                template = random.choice(SAMPLE_QUESTIONS)
                qid += 1
                questions.append({
                    "id": f"Q{qid:04d}",
                    "text": f"[{chapter['title']}] {template['text']}",
                    "options": template["options"],
                    "correctIndex": template["correct"],
                    "imageKey": template["image"],
                    "explanation": template["explanation"],
                    "chapterId": chapter["id"],
                    "moduleId": module["id"],
                    "difficulty": random.randint(1, 3),
                })
    return questions

def main():
    dataset = {
        "version": "1.0.0",
        "language": "cs",
        "modules": MODULES,
        "chapters": [c for chs in CHAPTERS.values() for c in chs],
        "questions": generate_questions(),
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(dataset, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"Generated {len(dataset['questions'])} questions -> {OUT}")

if __name__ == "__main__":
    main()
