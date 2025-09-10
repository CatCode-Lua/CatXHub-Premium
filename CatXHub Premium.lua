import pygame
import sys
import math
import random

# Inicializar pygame
pygame.init()

# Configuración de la pantalla
WIDTH, HEIGHT = 900, 600
screen = pygame.display.set_mode((WIDTH, HEIGHT))
pygame.display.set_caption("CatXHub Premium")

# Colores
BLUE = (0, 100, 255)
DARK_BLUE = (0, 80, 200)
WHITE = (255, 255, 255)
BLACK = (20, 20, 20)
GRAY = (40, 40, 40)
LIGHT_BLUE = (100, 180, 255)
PREMIUM_GOLD = (255, 215, 0)
HOVER_BLUE = (50, 150, 255)
RED = (255, 60, 60)
GREEN = (60, 255, 60)

# Fuentes
title_font = pygame.font.SysFont("arial", 48, bold=True)
section_font = pygame.font.SysFont("arial", 28, bold=True)
button_font = pygame.font.SysFont("arial", 20)
footer_font = pygame.font.SysFont("arial", 14)
status_font = pygame.font.SysFont("arial", 16)

# Estados de los botones
button_states = {
    "Fly": False,
    "Invisible": False,
    "Immortal": False,
    "Anti-Hit": False,
    "Speedhack": False,
    "Infinite Jump": False,
    "Noclip": False,
    "ESP Jugadores": False,
    "ESP Nombres": False,
    "Anti-Hit Premium": False,
    "Fly Premium": False,
    "Speedhack Premium": False
}

# Secciones
sections = ["Home", "Visual", "PREMIUM OP"]
current_section = "Home"

# Botones por sección
section_buttons = {
    "Home": ["Fly", "Invisible", "Immortal", "Anti-Hit", "Speedhack", "Infinite Jump", "Noclip"],
    "Visual": ["ESP Jugadores", "ESP Nombres"],
    "PREMIUM OP": ["Anti-Hit Premium", "Fly Premium", "Speedhack Premium"]
}

# Descripciones de las funciones
descriptions = {
    "Fly": "Personaje suspendido en el aire, movimiento a 30 studs sin gravedad",
    "Invisible": "Te hace invisible para otros jugadores (solo partículas visibles)",
    "Immortal": "Inmunidad total: no puedes morir o recibir daño",
    "Anti-Hit": "Protección contra golpes y congelamientos",
    "Speedhack": "Aumenta velocidad de 16 a 30 studs",
    "Infinite Jump": "Capacidad de saltar infinitamente/volar",
    "Noclip": "Atravesar paredes y objetos sin colisión",
    "ESP Jugadores": "Ver cajas de colisión de jugadores (color azul) a través de paredes",
    "ESP Nombres": "Ver nombres de jugadores a través de obstáculos",
    "Anti-Hit Premium": "Crea partícula de no colisión (20x20 studs de protección)",
    "Fly Premium": "Vuelo mejorado a 50 studs con movimiento fluido",
    "Speedhack Premium": "Velocidad aumentada a 50 studs"
}

# Efectos de partículas
particles = []

class Button:
    def __init__(self, x, y, width, height, text, is_premium=False):
        self.rect = pygame.Rect(x, y, width, height)
        self.text = text
        self.is_premium = is_premium
        self.hovered = False
        
    def draw(self, surface):
        # Determinar colores según el tipo de botón y estado
        if self.is_premium:
            color = PREMIUM_GOLD
            dark_color = (200, 170, 0)
            hover_color = (255, 230, 100)
        else:
            color = BLUE
            dark_color = DARK_BLUE
            hover_color = HOVER_BLUE
        
        # Efecto de hover
        if self.hovered:
            color = hover_color
        
        # Dibujar botón con borde blanco y efecto de profundidad
        pygame.draw.rect(surface, dark_color, 
                        (self.rect.x + 3, self.rect.y + 3, self.rect.width, self.rect.height), 
                        border_radius=10)
        pygame.draw.rect(surface, color, self.rect, border_radius=10)
        pygame.draw.rect(surface, WHITE, self.rect, 3, border_radius=10)
        
        # Dibujar texto
        text_surf = button_font.render(self.text, True, WHITE)
        text_rect = text_surf.get_rect(center=self.rect.center)
        surface.blit(text_surf, text_rect)
        
        # Indicador de estado activo
        if button_states.get(self.text, False):
            pygame.draw.circle(surface, GREEN, (self.rect.right - 15, self.rect.top + 15), 8)
            pygame.draw.circle(surface, WHITE, (self.rect.right - 15, self.rect.top + 15), 8, 2)
        else:
            pygame.draw.circle(surface, RED, (self.rect.right - 15, self.rect.top + 15), 8)
            pygame.draw.circle(surface, WHITE, (self.rect.right - 15, self.rect.top + 15), 8, 2)
        
        # Efecto de partículas para botones premium activos
        if self.is_premium and button_states.get(self.text, False):
            for _ in range(2):
                particles.append({
                    'x': self.rect.centerx + random.randint(-30, 30),
                    'y': self.rect.centery + random.randint(-30, 30),
                    'size': random.randint(2, 5),
                    'color': PREMIUM_GOLD,
                    'life': 30
                })
        
    def check_hover(self, pos):
        self.hovered = self.rect.collidepoint(pos)
        return self.hovered
        
    def check_click(self, pos):
        return self.rect.collidepoint(pos)

# Crear botones de sección
section_rects = []
section_width = WIDTH // len(sections)
for i, section in enumerate(sections):
    section_rects.append(pygame.Rect(i * section_width, 80, section_width, 40))

# Función para dibujar la interfaz
def draw_interface():
    # Fondo con degradado
    for y in range(HEIGHT):
        color = (
            max(10, min(40, int(20 + y * 0.03))),
            max(10, min(40, int(20 + y * 0.03))),
            max(10, min(40, int(20 + y * 0.03)))
        )
        pygame.draw.line(screen, color, (0, y), (WIDTH, y))
    
    # Dibujar barra superior con degradado
    for x in range(WIDTH):
        color = (
            max(20, min(60, int(40 + math.sin(x * 0.05) * 10))),
            max(20, min(60, int(40 + math.sin(x * 0.05) * 10))),
            max(20, min(60, int(40 + math.sin(x * 0.05) * 10)))
        )
        pygame.draw.line(screen, color, (x, 0), (x, 80))
    
    # Título con efecto de sombra
    title_shadow = title_font.render("CatXHub Premium", True, (0, 0, 0))
    screen.blit(title_shadow, (WIDTH // 2 - title_shadow.get_width() // 2 + 2, 17))
    
    title_text = title_font.render("CatXHub Premium", True, WHITE)
    screen.blit(title_text, (WIDTH // 2 - title_text.get_width() // 2, 15))
    
    # Dibujar secciones
    for i, section in enumerate(sections):
        color = LIGHT_BLUE if section == current_section else BLUE
        dark_color = DARK_BLUE if section == current_section else (0, 60, 150)
        
        # Efecto de profundidad
        pygame.draw.rect(screen, dark_color, 
                        (section_rects[i].x + 2, section_rects[i].y + 2, 
                         section_rects[i].width, section_rects[i].height), 
                        border_radius=5)
        
        pygame.draw.rect(screen, color, section_rects[i], border_radius=5)
        pygame.draw.rect(screen, WHITE, section_rects[i], 2, border_radius=5)
        
        section_text = section_font.render(section, True, WHITE)
        screen.blit(section_text, (section_rects[i].centerx - section_text.get_width() // 2, 
                                  section_rects[i].centery - section_text.get_height() // 2))
    
    # Dibujar botones de la sección actual
    buttons = []
    button_width, button_height = 250, 50
    spacing = 20
    start_x = (WIDTH - button_width) // 2
    start_y = 150
    
    for i, button_text in enumerate(section_buttons[current_section]):
        is_premium = "Premium" in button_text
        button = Button(start_x, start_y + i * (button_height + spacing), 
                       button_width, button_height, button_text, is_premium)
        buttons.append(button)
        button.draw(screen)
    
    # Dibujar descripción de la función seleccionada
    draw_description()
    
    # Dibujar footer
    pygame.draw.rect(screen, GRAY, (0, HEIGHT - 40, WIDTH, 40))
    footer_text = footer_font.render("© 2023 CatXHub Premium - All Rights Reserved", True, WHITE)
    screen.blit(footer_text, (WIDTH // 2 - footer_text.get_width() // 2, HEIGHT - 25))
    
    # Dibujar partículas
    draw_particles()
    
    return buttons

# Dibujar descripción de la función
def draw_description():
    mouse_pos = pygame.mouse.get_pos()
    description_text = "Pasa el cursor sobre un botón para ver su descripción"
    
    for button_text, desc in descriptions.items():
        # Crear un rectángulo virtual para cada botón
        button_index = None
        for i, btn in enumerate(section_buttons[current_section]):
            if btn == button_text:
                button_index = i
                break
        
        if button_index is not None:
            button_width, button_height = 250, 50
            spacing = 20
            start_x = (WIDTH - button_width) // 2
            start_y = 150
            
            button_rect = pygame.Rect(start_x, start_y + button_index * (button_height + spacing), 
                                     button_width, button_height)
            
            if button_rect.collidepoint(mouse_pos):
                description_text = desc
                break
    
    # Dibujar panel de descripción
    desc_background = pygame.Rect(WIDTH // 2 - 300, HEIGHT - 100, 600, 40)
    pygame.draw.rect(screen, GRAY, desc_background, border_radius=10)
    pygame.draw.rect(screen, WHITE, desc_background, 2, border_radius=10)
    
    desc_surface = status_font.render(description_text, True, WHITE)
    screen.blit(desc_surface, (desc_background.centerx - desc_surface.get_width() // 2, 
                              desc_background.centery - desc_surface.get_height() // 2))

# Dibujar partículas
def draw_particles():
    for particle in particles[:]:
        pygame.draw.circle(screen, particle['color'], 
                          (int(particle['x']), int(particle['y'])), 
                          particle['size'])
        particle['life'] -= 1
        if particle['life'] <= 0:
            particles.remove(particle)

# Bucle principal
running = True
clock = pygame.time.Clock()

while running:
    mouse_pos = pygame.mouse.get_pos()
    
    for event in pygame.event.get():
        if event.type == pygame.QUIT:
            running = False
            
        if event.type == pygame.MOUSEBUTTONDOWN:
            if event.button == 1:  # Clic izquierdo
                # Verificar clic en secciones
                for i, rect in enumerate(section_rects):
                    if rect.collidepoint(mouse_pos):
                        current_section = sections[i]
                        # Efecto de sonido al cambiar sección (simulado)
                        print("🔊 Sonido de clic")
                
                # Verificar clic en botones
                buttons = draw_interface()
                for button in buttons:
                    if button.check_click(mouse_pos):
                        button_states[button.text] = not button_states[button.text]
                        # Efecto de sonido al activar/desactivar (simulado)
                        if button_states[button.text]:
                            print(f"✅ {button.text} activado")
                        else:
                            print(f"❌ {button.text} desactivado")
    
    # Dibujar interfaz y obtener botones
    buttons = draw_interface()
    
    # Verificar hover
    for button in buttons:
        button.check_hover(mouse_pos)
    
    # Añadir partículas aleatorias para efectos visuales
    if random.random() < 0.05:
        particles.append({
            'x': random.randint(0, WIDTH),
            'y': random.randint(0, HEIGHT),
            'size': random.randint(1, 3),
            'color': (random.randint(100, 255), random.randint(100, 255), random.randint(200, 255)),
            'life': random.randint(20, 50)
        })
    
    pygame.display.flip()
    clock.tick(60)

pygame.quit()
sys.exit()