from PIL import Image, ImageDraw, ImageFont
import os

def generate_splash():
    # Paths
    logo_path = 'assets/logo/image.png' # NEW SOURCE
    output_path = 'assets/logo/splash_premium.png'
    
    # Check if logo exists
    if not os.path.exists(logo_path):
        print(f"Error: {logo_path} not found.")
        return

    try:
        # Load logo
        logo = Image.open(logo_path).convert("RGBA")
        
        # REMOVE WHITE BACKGROUND (Make transparent)
        # This handles the "white corners" issue from the source image
        # SMART BACKGROUND REMOVAL
        # Sample the top-left pixel to determine the background color
        bg_color = logo.getpixel((0, 0))
        print(f"Detected Background Color: {bg_color}")
        
        data = logo.getdata()
        new_data = []
        
        # Tolerance for color matching (e.g., compression artifacts)
        tolerance = 100 # INCREASED TOLERANCE
        
        for item in data:
            # Check if pixel matches background color within tolerance
            r_diff = abs(item[0] - bg_color[0])
            g_diff = abs(item[1] - bg_color[1])
            b_diff = abs(item[2] - bg_color[2])
            
            if r_diff < tolerance and g_diff < tolerance and b_diff < tolerance:
                 new_data.append((0, 0, 0, 0)) # Fully transparent
            else:
                new_data.append(item)
        logo.putdata(new_data)
        # Determine canvas size
        width, height = logo.size
        
        # Calculate new canvas size to accommodate text
        # Add 40% to height for text (increased for better spacing)
        canvas_width = int(width * 1.5)
        canvas_height = int(height * 2.0)
        
        # Create transparent canvas
        canvas = Image.new('RGBA', (canvas_width, canvas_height), (0, 0, 0, 0))
        
        # PADDING variables
        # Increase padding slightly for "breathing room"
        padding_top = int(height * 0.1) 
        
        # Font settings
        text_main = "Veda Scholars"
        text_tagline = "Education to Employment"
        font_color = "#C6A24F" # Gold
        
        # Load Fonts
        try:
            # Main Title - INCREASED SIZE
            font_size_main = int(height * 0.18) # Was 0.15
            font_main = ImageFont.truetype("arialbd.ttf", font_size_main)
            
            # Tagline - INCREASED SIZE
            font_size_tagline = int(height * 0.10) # Was 0.08
            font_tagline = ImageFont.truetype("arial.ttf", font_size_tagline)
        except IOError:
            font_main = ImageFont.load_default()
            font_tagline = ImageFont.load_default()

        draw = ImageDraw.Draw(canvas)
        
        # Measure Texts
        bbox_main = draw.textbbox((0, 0), text_main, font=font_main)
        w_main = bbox_main[2] - bbox_main[0]
        h_main = bbox_main[3] - bbox_main[1]
        
        bbox_tag = draw.textbbox((0, 0), text_tagline, font=font_tagline)
        w_tag = bbox_tag[2] - bbox_tag[0]
        h_tag = bbox_tag[3] - bbox_tag[1]
        
        # Calculate Total Height of Content (Logo + Padding + Main + Padding + Tagline)
        padding_1 = int(height * 0.1)
        padding_2 = int(height * 0.05)
        
        total_content_height = height + padding_1 + h_main + padding_2 + h_tag
        
        # Starting Y position to center everything vertically
        start_y = (canvas_height - total_content_height) // 2
        
        # Draw Logo
        logo_x = (canvas_width - width) // 2
        logo_y = start_y
        canvas.paste(logo, (logo_x, logo_y), logo)
        
        # Draw Main Text
        text_main_x = (canvas_width - w_main) // 2
        text_main_y = logo_y + height + padding_1
        draw.text((text_main_x, text_main_y), text_main, font=font_main, fill=font_color)
        
        # Draw Tagline
        text_tag_x = (canvas_width - w_tag) // 2
        text_tag_y = text_main_y + h_main + padding_2
        draw.text((text_tag_x, text_tag_y), text_tagline, font=font_tagline, fill=font_color)

        # Save combined premium splash (For old Androids - Full Screen)
        output_premium = 'assets/logo/splash_premium.png'
        canvas.save(output_premium)
        print(f"Successfully generated {output_premium}")
        
        # GENERATE ANDROID 12 SAFE VERSION (Scaled down to fit in circle)
        # Android 12 mask is a circle. We need the content to fit inside approx 2/3 of the size.
        # Let's resize the content to 50% of the canvas size to be safe.
        
        # Create a new canvas for the safe version
        safe_canvas = Image.new('RGBA', (canvas_width, canvas_height), (0, 0, 0, 0))
        
        # We need to resize the 'canvas' (which has the content) down
        # But 'canvas' is the whole image. Let's effectively scale the content.
        
        # Crop the content first? Or just paste the 'canvas' resized into 'safe_canvas'
        # Let's resize the 'canvas' image down by 50%
        scale_factor = 0.55 # Slightly more than half
        new_w = int(canvas_width * scale_factor)
        new_h = int(canvas_height * scale_factor)
        
        resized_content = canvas.resize((new_w, new_h), Image.LANCZOS)
        
        # Paste centered
        safe_x = (canvas_width - new_w) // 2
        safe_y = (canvas_height - new_h) // 2
        
        safe_canvas.paste(resized_content, (safe_x, safe_y))
        
        output_safe = 'assets/logo/splash_android12_safe.png'
        safe_canvas.save(output_safe)
        print(f"Successfully generated {output_safe}")

        # GENERATE CLEAN LOGO ONLY (For Flutter Splash)
        # We already have 'logo' with white removed in the 'logo' variable from earlier
        # But 'logo' might be the original size. Let's save it.
        clean_logo_path = 'assets/logo/image_clean.png'
        logo.save(clean_logo_path)
        print(f"Successfully generated {clean_logo_path}")
        
    except Exception as e:
        print(f"Error generating splash: {e}")

if __name__ == "__main__":
    generate_splash()
