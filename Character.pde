class Character {
  PVector pos;
  PVector vel;
  int health;
  int maxHealth;
  float w, h;
  boolean alive;
  
  // Collision cooldown to prevent continuous damage
  int lastCollisionTime;
  int collisionCooldown = 500; // ms
  
  Character(float x, float y, float w, float h, int health) {
    this.pos = new PVector(x, y);
    this.vel = new PVector(0, 0);
    this.w = w;
    this.h = h;
    this.health = health;
    this.maxHealth = health;
    this.alive = true;
    this.lastCollisionTime = 0;
  }
  
  void update() {
    pos.add(vel);
    constrainToScreen();
  }
  
  void constrainToScreen() {
    pos.x = constrain(pos.x, w / 2, width - w / 2);
    pos.y = constrain(pos.y, h / 2, height - h / 2);
  }
  
  boolean collidesWith(Character other) {
    return abs(pos.x - other.pos.x) < (w + other.w) / 2 &&
           abs(pos.y - other.pos.y) < (h + other.h) / 2;
  }
  
  boolean collidesWithProjectile(Projectile p) {
    return abs(pos.x - p.pos.x) < (w + p.w) / 2 &&
           abs(pos.y - p.pos.y) < (h + p.h) / 2;
  }
  
  void takeDamage(int dmg) {
    if (millis() - lastCollisionTime > collisionCooldown) {
      health -= dmg;
      lastCollisionTime = millis();
      if (health <= 0) {
        health = 0;
        alive = false;
      }
    }
  }
  
  void drawCharacter() {
    // Placeholder - overridden by subclasses
  }
  
  void drawHealthBar() {
    float barW = w * 1.2;
    float barH = 4;
    float barX = pos.x - barW / 2;
    float barY = pos.y - h / 2 - 10;
    
    noStroke();
    fill(40);
    rect(barX, barY, barW, barH);
    
    float healthPercent = (float) health / maxHealth;
    if (healthPercent > 0.5) fill(0, 200, 0);
    else if (healthPercent > 0.25) fill(200, 200, 0);
    else fill(200, 0, 0);
    rect(barX, barY, barW * healthPercent, barH);
  }
}
