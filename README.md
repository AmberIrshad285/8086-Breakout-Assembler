# 8086-Breakout-Assembler
A feature-rich 16-bit Breakout game built in x86 Assembly. Features a level system with color-matching mechanics, keyboard interrupts, and a secure user authentication layer designed for the emu8086 platform.
Introduction
This project is a two-level Breakout Game developed in 8086 Assembly Language using DOS interrupts for graphics and user interaction. The game features a password authentication system, colored graphics, paddle controls, brick-breaking mechanics, and progressive difficulty across two distinct levels.
The game is designed to demonstrate low-level programming concepts including direct video memory manipulation, keyboard input handling, collision detection algorithms, and game state management in assembly language.
 Problem Statement
Traditional arcade games require users to have quick reflexes and strategic thinking. This project aims to recreate the classic Breakout game experience while addressing the following challenges:
User Authentication: Implementing a secure login system where users can create their own username and password
Progressive Difficulty: Designing two distinct levels with increasing complexity
Real-time Interaction: Managing smooth paddle movement and arrow shooting mechanics
Color Matching Challenge: Creating an innovative Level 2 where players must match paddle colors with brick colors
Score Management: Tracking and displaying player progress throughout the game
Visual Appeal: Creating an attractive, colorful interface using text-mode graphics.
Project Scope
In Scope:
Username and password setup system with confirmation
Two-level gameplay with distinct mechanics
Real-time keyboard input handling (Arrow keys, Space, ESC, L)
Direct video memory manipulation for graphics rendering
Score tracking and display system
Chance/life system for Level 2
Color-coded bricks and paddle system
Exit confirmation dialog
Instructions screen
Border and UI element rendering
Level progression and completion screens
Chances/lives system for Level 2
Out of Scope:
Sound effects and background music
High score persistence (scores reset on exit)
Multiple user account management
Network/multiplayer functionality
Advanced graphics (limited to text-mode characters)
Ball physics (uses arrow-based shooting instead)

Project Features
1. Authentication System
Username Input: Users can create a custom username (up to 15 characters)
Password Creation: Set a custom password (up to 15 characters)
Password Confirmation: Verify password by re-entering
Mismatch Handling: Automatic retry if passwords don't match
Visual Feedback: Asterisks (*) displayed for password characters
2. User Interface Features
Colored Welcome Screen: Cyan background with yellow borders
Interactive Instructions: Accessible via 'I' key press from welcome screen
Dynamic Score Display: Real-time score updates during gameplay
Level Indicator: Shows current level (1 or 2)
Chances Display: Shows remaining chances in Level 2
Control Instructions: Persistent display of game controls at bottom
3. Gameplay Features
Level 1: Classic Breakout
16 bricks arranged in 2 rows (8 columns each)
Yellow colored bricks
Paddle movement with arrow keys
Arrow shooting mechanism (space bar)
5 points per brick destroyed
Level completion triggers Level 2
Level 2: Color Match Challenge
16 colorful bricks (Red, Green, Blue, Yellow pattern)
Dynamic paddle color cycling (matches brick colors)
Color-matching requirement: paddle color must match brick color
10 points per correctly matched brick
3 chances for wrong color matches
Game resets if all chances lost
4. Control Features
LEFT/RIGHT Arrows: Move paddle horizontally
SPACE: Launch arrow projectile
ESC: Trigger exit confirmation dialog
L Key: Skip to Level 2 (cheat feature)
Y/N Keys: Confirm or cancel game exit
5. Visual Features
Direct video memory manipulation for fast rendering
Color-coded bricks and paddle
Character-based graphics using ASCII extended characters
Smooth paddle movement
Arrow projectile visualization
Border frames around game area
Implementation Structure
Memory Model

Uses small memory model (code and data in single 64KB segment)
256-byte stack allocation
 Data Segment Structure
1.Authentication Data

2.Game State Variables
3.Color Management
4.Brick Arrays

Code Segment Procedures

Procedure
Purpose
Key Operations
main
Initialize data segment
Call screens
InstantColoredScreen
Welcome screen display
Draw borders, show title and name 
ShowInstructions
Display game instructions
Multiline text output,key wait
UsernamePasswordSetup
Handle user authentication
Masked input, character validation
CheckPasswordMatch
Verify Password confirmation
String comparison loop
GameScreen
Main game loop
Input handling,rendering, collision
InitLevel2Colors
Initialize level 2 colors
Set brick color pattern
ShowLevelComplete
Level transition screen
Display completion message
Exit Confirmation
Exit Dialog box
Y/N Handling
DrawBricks
Render brick array
Video memory block fills
DrawPaddle
Render paddle
Colored Character output
DrawArrow
Render Projectile
Single character display
MoveArrow
Update arrow position
Decrement Y coordinate
ChechArrowCollision
Collision detection
 Row/column calculation, color match 
CyclePaddleColor
Change paddle color
Index increment with wrap-around
UpdateScore
Refresh score display
Number to ASCII conversion
PrintNumber
Convert number to text
Division by 10 algorithm 
ClearPaddleArea
Erase paddle row
Fill with background color
ClearArrowArea
Erase arrow position
Single cell clear 
ClearSpecificBrick
Remove brick visual
6-character block clear

Video Memory Architecture 
The game uses” direct video memory access” at segment `0B800h` for text mode 3 (80x25 color text):  

Memory Layout: 
Each character cell = 2 bytes 
Byte 1: ASCII character code
Byte 2: Attribute byte (color) 
- Bits 0-3: Foreground color 
- Bits 4-6: Background color 
- Bit 7: Blink bit Screen 
Position Calculation: offset = (row * 80 + column) * 2 

Color Codes Used: 
- `09h` - Blue 
- `0Ah` - Green 
- `0Ch` - Red
- `0Eh` - Yellow 
- `0Fh` - White 
- `3Fh` - Cyan background  

Collision Detection Algorithm 
Arrow-Brick Collision:
1. Check if arrow Y-coordinate matches brick rows (3 or 4) 
2. Calculate brick column index: column = (arrow_x - 10) / 8
3. Validate column is within range (0-7) 
4. Calculate brick array index: index = column + (row * 8) 
5. Check if brick is active (bricks[index] == 1) 
6. [Level 2 Only] Compare paddle_color with brick_colors[index] 
7. Process hit: destroy brick or decrement chances

Color cycling mechanism:
color_cycle = [Blue(09h), Red(0Ch), Yellow(0Eh), Green(0Ah)]
color_index = 0 (initial)

On successful brick break:
color_index = (color_index + 1) % 4
paddle_color = color_cycle[color_index]
# Screenshots
<img width="470" height="267" alt="B1" src="https://github.com/user-attachments/assets/d54a7cb2-6543-4953-a78b-2026761f671d" />
<img width="468" height="264" alt="B2" src="https://github.com/user-attachments/assets/821e405f-674d-4a12-968a-590912e7b240" />
<img width="471" height="261" alt="B3" src="https://github.com/user-attachments/assets/4b852198-5793-43e5-be34-b7273996c966" />
<img width="474" height="258" alt="B4" src="https://github.com/user-attachments/assets/3f4b34d6-a4e1-4167-963c-12b7a4a6a4f7" />
<img width="470" height="258" alt="B5" src="https://github.com/user-attachments/assets/788a745e-0a35-4e26-9f6a-6e99cd2dd1be" />
<img width="465" height="264" alt="B6" src="https://github.com/user-attachments/assets/734750ed-5d73-419c-8880-165ec8cd947e" />
<img width="471" height="268" alt="B7" src="https://github.com/user-attachments/assets/8cf9b684-0a68-463e-8545-9a997e7abf8d" />
<img width="469" height="262" alt="B8" src="https://github.com/user-attachments/assets/1125916e-eca9-44ba-a452-b6322f64e6e2" />
<img width="472" height="261" alt="B9" src="https://github.com/user-attachments/assets/5ccc4f0d-fa19-4ae8-9d55-2a4277419ffe" />
<img width="469" height="262" alt="B10" src="https://github.com/user-attachments/assets/ced93368-1cc6-4b21-9c37-feaa891c6a35" />
<img width="471" height="265" alt="B11" src="https://github.com/user-attachments/assets/4715f16b-8e3c-4962-8f6b-5e74e3be4739" />
<img width="468" height="261" alt="B12" src="https://github.com/user-attachments/assets/4765c6f7-894f-4534-a14c-10c98b3d9ced" />
<img width="469" height="246" alt="B13" src="https://github.com/user-attachments/assets/4508ca13-6b95-4c02-ad52-b15c30e18623" />





