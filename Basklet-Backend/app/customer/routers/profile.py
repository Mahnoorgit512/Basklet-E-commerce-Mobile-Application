
from pathlib import Path
from uuid import uuid4

from fastapi import (
    APIRouter,
    Depends,
    HTTPException,
    UploadFile,
    File,
)
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_user
from app.customer.models.users import User
from app.customer.models.user_profile import UserProfile
from app.customer.schemas.user import (
    UserProfileUpdate,
    CompleteProfileResponse,
    UserProfileResponse,
)
from app.customer.services.profile_service import (
    get_user_profile,
    update_user_profile,
)

router = APIRouter(
    prefix="/profile",
    tags=["User Profile"]
)

UPLOAD_DIR = Path("uploads/profile_images")
MAX_IMAGE_SIZE = 5 * 1024 * 1024

ALLOWED_EXTENSIONS = {
    ".jpg": ".jpg",
    ".jpeg": ".jpg",
    ".png": ".png",
    ".webp": ".webp",
}

ALLOWED_CONTENT_TYPES = {
    "image/jpeg",
    "image/png",
    "image/webp",
}


@router.get(
    "/me",
    response_model=CompleteProfileResponse
)
def read_profile(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        return get_user_profile(db, current_user.id)
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))


@router.patch(
    "/me",
    response_model=CompleteProfileResponse
)
def edit_profile(
    data: UserProfileUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        return update_user_profile(
            db,
            current_user.id,
            data.full_name
        )
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))


@router.post(
    "/image",
    response_model=UserProfileResponse
)
async def upload_profile_image(
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    filename_extension = Path(file.filename or "").suffix.lower()

    extension = ALLOWED_EXTENSIONS.get(filename_extension)

    if not extension:
        raise HTTPException(
            status_code=400,
            detail="Only JPG, JPEG, PNG and WEBP images are allowed."
        )

    image_data = await file.read()

    if not image_data:
        raise HTTPException(
            status_code=400,
            detail="The uploaded image is empty."
        )

    if len(image_data) > MAX_IMAGE_SIZE:
        raise HTTPException(
            status_code=400,
            detail="Image size must not exceed 5 MB."
        )

    # Validate the actual image content instead of relying only
    # on the MIME type supplied by the browser or device.
    is_valid_image = (
        image_data.startswith(b"\xff\xd8\xff")
        if extension == ".jpg"
        else image_data.startswith(b"\x89PNG\r\n\x1a\n")
        if extension == ".png"
        else image_data.startswith(b"RIFF")
        and image_data[8:12] == b"WEBP"
        if extension == ".webp"
        else False
    )

    if not is_valid_image:
        raise HTTPException(
            status_code=400,
            detail="The selected file is not a valid JPG, PNG or WEBP image."
        )

    profile = db.query(UserProfile).filter(
        UserProfile.user_id == current_user.id
    ).first()

    if not profile:
        raise HTTPException(
            status_code=404,
            detail="User profile not found."
        )

    UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

    filename = f"{uuid4().hex}{extension}"
    image_path = UPLOAD_DIR / filename

    old_image = profile.profile_image

    try:
        image_path.write_bytes(image_data)

        profile.profile_image = f"/uploads/profile_images/{filename}"

        db.commit()
        db.refresh(profile)

    except Exception:
        db.rollback()

        if image_path.exists():
            image_path.unlink()

        raise HTTPException(
            status_code=500,
            detail="Unable to save profile image."
        )

    # Delete the old image only after the new image is saved.
    if old_image:
        old_path = Path(old_image.lstrip("/"))

        if (
            old_path.parts[:2] == ("uploads", "profile_images")
            and old_path.exists()
            and old_path.is_file()
        ):
            old_path.unlink()

    return profile
