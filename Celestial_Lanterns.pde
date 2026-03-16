/**
 * Project: Celestial Lanterns (Filipino Parol Edition)
 * Artist: Frances Parker
 * * FEATURES:
 * - 5-Class Object-Oriented Structure
 * - Traditional Filipino Color Palette (Red, Gold, Blue, Green)
 * - Capiz-shell "flicker" logic
 */

CelestialEngine engine;

void setup() {
  // Processing P2D renderer for better performance with many particles
  fullScreen(P2D); 
  colorMode(HSB, 360, 100, 100, 255); 
  smooth(8);
  engine = new CelestialEngine();
}

void draw() {
  engine.run();
}

void keyPressed() {
  engine.handleKeys();
}

void mousePressed() {
  engine.handleClick();
}

void mouseDragged() {
  engine.handleDrag();
}

// ==========================================
// 1. THE ENGINE CLASS (The Coordinator)
// ==========================================
class CelestialEngine {
  ArrayList<Parol> parols = new ArrayList<Parol>();
  ArrayList<Particle> particles = new ArrayList<Particle>();
  ArrayList<Star> starfield = new ArrayList<Star>();
  ArrayList<ShootingStar> comets = new ArrayList<ShootingStar>();
  
  float universeBreath;
  PFont brandFont;
  boolean isFull = true;

  CelestialEngine() {
    refreshStars();
    // The Central "Sun" Parol - Traditional Gold
    parols.add(new Parol(0, 0.0006, 2.0, color(50, 90, 100))); 
    brandFont = createFont("Serif", 28);
  }

  void refreshStars() {
    starfield.clear();
    for (int i = 0; i < 600; i++) starfield.add(new Star());
  }

  color getParolColor() {
    float r = random(100);
    if (r < 25)      return color(0, 95, 100);   // Filipino Red
    else if (r < 50) return color(50, 90, 100);  // Capiz Gold
    else if (r < 75) return color(215, 90, 100); // Royal Blue
    else             return color(145, 90, 80);  // Emerald Green
  }

  void run() {
    // 1. Background Logic
    blendMode(BLEND); 
    fill(260, 60, 8, 45); // Deep midnight navy
    noStroke();
    rect(0, 0, width, height);
    
    universeBreath = map(sin(frameCount * 0.012), -1, 1, 0.96, 1.04);
    for (Star s : starfield) s.display();

    // 2. Center-relative Layers
    pushMatrix();
    translate(width/2, height/2);
    
    if (random(1000) > 994) comets.add(new ShootingStar(particles));

    blendMode(ADD);
    
    // Shooting Stars
    for (int i = comets.size()-1; i >= 0; i--) {
      ShootingStar cs = comets.get(i);
      cs.update();
      cs.display();
      if (cs.isDead()) comets.remove(i);
    }

    // Particles
    if (particles.size() > 2500) particles.remove(0);
    for (int i = particles.size()-1; i >= 0; i--) {
      Particle p = particles.get(i);
      p.update();
      p.display();
      if (p.isDead()) particles.remove(i);
    }

    // Parol Lanterns
    for (int i = parols.size()-1; i >= 0; i--) {
      Parol p = parols.get(i);
      p.update();
      p.display(universeBreath);
    }
    popMatrix();

    // 3. UI Overlay
    drawUI();
  }

  void drawUI() {
    blendMode(BLEND); 
    float sigAlpha = map(sin(frameCount * 0.01), -1, 1, 40, 180);
    resetMatrix();
    textFont(brandFont);
    textAlign(RIGHT);
    fill(0, 0, 100, sigAlpha); 
    text("Frances Creates", width - 60, height - 60);

    if (frameCount < 400) {
      textAlign(LEFT);
      textSize(14);
      fill(0, 0, 100, map(frameCount, 300, 400, 150, 0));
      text("[F] Toggle Screen  [ESC] Exit", 40, height - 60);
    }
  }

  void handleKeys() {
    if (key == 'f' || key == 'F') {
      isFull = !isFull;
      if (!isFull) surface.setSize(1280, 720);
      else surface.setSize(displayWidth, displayHeight);
      refreshStars();
    }
  }

  void handleClick() {
    boolean hit = false;
    float mx = mouseX - width/2;
    float my = mouseY - height/2;
    
    for (int i = parols.size() - 1; i >= 1; i--) {
      if (parols.get(i).checkHit(mx, my, universeBreath)) {
        parols.get(i).explode(particles, universeBreath);
        parols.remove(i);
        hit = true;
        break;
      }
    }
    if (!hit) spawnParol(mouseX, mouseY);
  }

  void handleDrag() { if (frameCount % 10 == 0) spawnParol(mouseX, mouseY); }

  void spawnParol(float mx, float my) {
    if (parols.size() < 30) { 
      float dx = (mx - width/2) / 1.4;
      float dy = (my - height/2);
      float d = sqrt(dx*dx + dy*dy) / universeBreath;
      parols.add(new Parol(d, random(0.001, 0.005), random(0.4, 0.8), getParolColor()));
    }
  }
}

// ==========================================
// 2. THE STAR CLASS
// ==========================================
class Star {
  float x, y, b, s, h;
  Star() { 
    x = random(width); 
    y = random(height); 
    b = random(30, 80); 
    s = random(0.01, 0.04); 
    h = random(360); 
  }
  void display() { 
    stroke(h, 20, b * map(sin(frameCount * s), -1, 1, 0.2, 1.2)); 
    strokeWeight(random(1, 2.5)); 
    point(x, y); 
  }
}

// ==========================================
// 3. THE PAROL CLASS
// ==========================================
class Parol {
  float orbitDist, orbitSpeed, orbitAngle, selfRotation = 0, sizeScale, alphaValue = 0;
  color baseColor;
  
  Parol(float d, float s, float sc, color c) { 
    orbitDist = d; orbitSpeed = s; sizeScale = sc; baseColor = c; orbitAngle = random(TWO_PI); 
  }
  
  void update() { 
    orbitAngle += orbitSpeed; 
    selfRotation += 0.01; 
    alphaValue = lerp(alphaValue, 230, 0.05); 
  }
  
  void display(float breath) {
    pushMatrix();
    translate(cos(orbitAngle) * orbitDist * 1.4 * breath, sin(orbitAngle) * orbitDist * breath);
    scale(sizeScale * breath);
    rotate(selfRotation);
    
    for (int i = 0; i < 5; i++) {
      pushMatrix();
      rotate(TWO_PI / 5 * i);
      float flicker = map(sin(frameCount * 0.08 + i), -1, 1, 0.9, 1.1);
      
      // Glow Layer
      noFill();
      strokeWeight(8); 
      stroke(hue(baseColor), saturation(baseColor), brightness(baseColor), alphaValue * 0.15);
      drawStarShape(32 * flicker, 80 * flicker);
      
      // Main Color Layer
      strokeWeight(2); 
      stroke(hue(baseColor), saturation(baseColor), brightness(baseColor), alphaValue);
      drawStarShape(32 * flicker, 80 * flicker);
      
      // Inner Capiz Highlight
      stroke(0, 0, 100, alphaValue * 0.5);
      strokeWeight(0.5);
      drawStarShape(28 * flicker, 70 * flicker);
      
      popMatrix();
    }
    popMatrix();
  }

  void drawStarShape(float inner, float outer) {
    beginShape();
    for (int i = 0; i < 5; i++) {
      float angle = TWO_PI / 5 * i;
      float nextAngle = angle + TWO_PI / 10;
      vertex(cos(angle) * outer, sin(angle) * outer);
      vertex(cos(nextAngle) * inner, sin(nextAngle) * inner);
    }
    endShape(CLOSE);
  }

  boolean checkHit(float mx, float my, float breath) {
    float px = cos(orbitAngle) * orbitDist * 1.4 * breath;
    float py = sin(orbitAngle) * orbitDist * breath;
    return dist(mx, my, px, py) < 85 * sizeScale * breath;
  }

  void explode(ArrayList<Particle> pList, float breath) {
    float px = cos(orbitAngle) * orbitDist * 1.4 * breath;
    float py = sin(orbitAngle) * orbitDist * breath;
    for (int i = 0; i < 100; i++) pList.add(new Particle(px, py, false, baseColor));
  }
}

// ==========================================
// 4. THE PARTICLE CLASS
// ==========================================
class Particle {
  PVector pos, vel; float life = 255, decay; color c;
  Particle(float x, float y, boolean isTrail, color parentCol) {
    pos = new PVector(x, y);
    if (isTrail) {
      vel = PVector.random2D().mult(random(0.2, 1.5));
      c = color(hue(parentCol), 40, 100, 150);
      decay = random(2.0, 5.0);
    } else {
      vel = PVector.random2D().mult(random(3, 8));
      c = color(hue(parentCol), 95, 100); 
      decay = 4.0;
    }
  }
  void update() { pos.add(vel); vel.mult(0.96); life -= decay; }
  void display() { 
    stroke(c, life); 
    strokeWeight(random(1.5, 3.5)); 
    point(pos.x, pos.y); 
  }
  boolean isDead() { return life <= 0; }
}

// ==========================================
// 5. THE SHOOTING STAR CLASS
// ==========================================
class ShootingStar {
  PVector pos, vel;
  float life = 255;
  color cometHue;
  ArrayList<Particle> targetList;

  ShootingStar(ArrayList<Particle> pList) {
    targetList = pList;
    float startX = random(1) > 0.5 ? -width/2 - 300 : width/2 + 300;
    pos = new PVector(startX, random(-height/2, height/2));
    vel = new PVector((startX < 0 ? 1 : -1) * random(15, 30), random(-4, 4));
    cometHue = color(50, 40, 100); // Warm Capiz-White
  }
  void update() {
    pos.add(vel);
    if (frameCount % 2 == 0) targetList.add(new Particle(pos.x, pos.y, true, cometHue));
    if (abs(pos.x) > width || abs(pos.y) > height) life = 0;
  }
  void display() {
    stroke(cometHue, 200);
    strokeWeight(3);
    line(pos.x, pos.y, pos.x - vel.x * 1.5, pos.y - vel.y * 1.5);
  }
  boolean isDead() { return life <= 0; }
}
