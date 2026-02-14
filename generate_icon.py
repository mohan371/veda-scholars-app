from PIL import Image, ImageDraw

def create_icon(path):
    # Create a 1024x1024 image with navy blue background
    img = Image.new('RGB', (1024, 1024), color='#1A237E')
    d = ImageDraw.Draw(img)
    
    # Draw a gold circle in the center
    d.ellipse([256, 256, 768, 768], fill='#FFD700')
    
    # Save
    img.save(path)
    print(f"Icon saved to {path}")

if __name__ == "__main__":
    create_icon('assets/images/icon.png')
