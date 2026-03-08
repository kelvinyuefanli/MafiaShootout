class Pickup {
  PVector pos;
  float w, h;
  boolean active;
  int type; // 0 = money, 1 = health
  int value;
  float bobOffset;
  float bobSpeed;
  int spawnTime;
  int lifetime = 15000; // disappear after 15 seconds
  float magnetRange = 60;
  float magnetSpeed = 3;
  
  Pickup(float x, float y, int type, int value) {
    this.pos = new PVector(x, y);
    this.w = (type == 2) ? 22 : (type == 1) ? 16 : 12;
    this.h = (type == 2) ? 14 : (type == 1) ? 16 : 10;
    this.active = true;
    this.type = type;
    this.value = value;
    this.bobOffset = random(TWO_PI);
    this.bobSpeed = random(0.04, 0.07);
    this.spawnTime = millis();
    if (type == 2) {
      this.lifetime = 30000;
      this.magnetRange = 100;
    }
  }
  
  void update() {
    if (!active) return;
    
    if (millis() - spawnTime > lifetime) {
      active = false;
      return;
    }
    
    // Magnetic attraction to player
    if (gamePlayer != null && gamePlayer.alive) {
      float dist = PVector.dist(pos, gamePlayer.pos);
      if (dist < magnetRange) {
        PVector dir = PVector.sub(gamePlayer.pos, pos).normalize();
        pos.add(PVector.mult(dir, magnetSpeed * (1 - dist / magnetRange)));
      }
    }
  }
  
  boolean collidesWithPlayer(Player p) {
    return abs(pos.x - p.pos.x) < (w + p.w) / 2 &&
           abs(pos.y - p.pos.y) < (h + p.h) / 2;
  }
  
  void drawPickup() {
    if (!active) return;
    
    float fadeAlpha = 255;
    int remaining = lifetime - (millis() - spawnTime);
    if (remaining < 3000) {
      fadeAlpha = ((millis() / 150) % 2 == 0) ? 255 : 100;
    }
    
    pushMatrix();
    translate(pos.x, pos.y);
    
    if (type == 0) {
      drawMoneyPickup(fadeAlpha);
    } else if (type == 1) {
      drawHealthPickup(fadeAlpha);
    } else {
      drawWeaponPickup(fadeAlpha);
    }
    
    popMatrix();
  }
  
  void drawMoneyPickup(float alpha) {
    // Glow
    noStroke();
    fill(100, 200, 50, 30 * (alpha / 255));
    ellipse(0, 0, 20, 20);
    
    // Money bag
    fill(80, 130, 50, alpha);
    rect(-5, -3, 10, 8);
    // Bag top
    fill(70, 120, 45, alpha);
    ellipse(0, -3, 10, 6);
    
    // $ symbol
    fill(255, 220, 50, alpha);
    textSize(8);
    textAlign(CENTER, CENTER);
    text("$", 0, 1);
    
    // Value text above
    fill(100, 220, 50, alpha * 0.8);
    textSize(7);
    text("$" + value, 0, -12);
  }
  
  void drawHealthPickup(float alpha) {
    noStroke();
    fill(255, 50, 50, 30 * (alpha / 255));
    ellipse(0, 0, 24, 24);
    
    fill(240, 240, 240, alpha);
    rect(-7, -7, 14, 14);
    
    fill(200, 30, 30, alpha);
    rect(-2, -6, 4, 12);
    rect(-6, -2, 12, 4);
    
    noFill();
    stroke(180, 20, 20, alpha);
    strokeWeight(1);
    rect(-7, -7, 14, 14);
    noStroke();
    
    fill(255, 100, 100, alpha * 0.8);
    textSize(7);
    textAlign(CENTER, CENTER);
    text("+" + value + "HP", 0, -14);
  }
  
  void drawWeaponPickup(float alpha) {
    // Pulsing gold glow
    float pulse = sin(millis() * 0.008) * 0.3 + 0.7;
    noStroke();
    fill(255, 220, 50, 50 * pulse * (alpha / 255));
    ellipse(0, 0, 36, 36);
    fill(255, 200, 50, 30 * pulse * (alpha / 255));
    ellipse(0, 0, 48, 48);
    
    // Tommy gun icon
    fill(80, 60, 40, alpha);
    rect(-10, -2, 20, 3);
    fill(50, 40, 30, alpha);
    rect(-6, 0, 8, 5);
    fill(70, 55, 40, alpha);
    ellipse(-3, 4, 6, 6);
    fill(60, 50, 35, alpha);
    rect(-1, 4, 3, 5);
    
    // Gold stars
    fill(255, 220, 50, alpha);
    textSize(6);
    textAlign(CENTER, CENTER);
    text("★", -8, -8);
    text("★", 8, -8);
    
    // Label
    fill(255, 220, 50, alpha);
    textSize(7);
    text("UPGRADE!", 0, -15);
  }
}
