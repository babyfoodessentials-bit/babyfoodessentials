import json

condition_tags = {
    "dairy-free", "iron-rich", "constipation relief", "diarrhea relief", "calcium rich", "gluten free", "weight gain", "brain boost", "immunity boost", "sick days", "teething"
}

with open('assets/data/recipes.json', 'r') as f:
    data = json.load(f)

added_tags = 0
for recipe in data["english"]:
    for tag in recipe["tags"]:
        if tag in condition_tags:
            added_tags += 1

print(f"Total tags added: {added_tags}")
