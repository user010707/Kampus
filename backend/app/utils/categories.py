from app.database import query
from app.utils.errors import ApiError
from app.utils.validation import get_text


def get_category_id(data):
    """Turn the category name in the body into its id. None when it is empty."""
    name = get_text(data, "category", "Category")
    if name is None:
        return None
    row = query(
        "SELECT category_id FROM categories WHERE name = %s ORDER BY category_id LIMIT 1",
        (name,),
        one=True,
    )
    if row is None:
        raise ApiError("Unknown category")
    return row["category_id"]
