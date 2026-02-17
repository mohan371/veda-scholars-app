from PIL import Image

def check_bounds():
    img_path = 'assets/logo/image_clean.png'
    try:
        img = Image.open(img_path)
        print(f"Original Size: {img.size}")
        bbox = img.getbbox()
        if bbox:
            print(f"Content Bounding Box: {bbox}")
            # Calculate empty space
            left, top, right, bottom = bbox
            width, height = img.size
            print(f"Top Margin: {top}")
            print(f"Bottom Margin: {height - bottom}")
            print(f"Content Height: {bottom - top}")
        else:
            print("Image is completely transparent!")
    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    check_bounds()
