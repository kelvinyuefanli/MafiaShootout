class Projectile {
  PVector pos;
  PVector vel;
  float w, h;
  boolean active;
  boolean isPlayerBullet;
  color bulletColor;
  
  Projectile(float x, float y, float vx, float vy, boolean isPlayerBullet) {
    this.pos = new PVector(x, y);
    this.vel = new PVector(vx, vy);
    this.w = 6;
    this.h = 6;
    this.active = true;
    this.isPlayerBullet = isPlayerBullet;
    this.bulletColor = isPlayerBullet ? color(255, 220, 50) : color(255, 80, 80);
  }
  
  void update() {
    pos.add(vel);
    if (pos.x < -10 || pos.x > width + 10 || pos.y < -10 || pos.y > height + 10) {
      active = false;
    }
  }
  
  boolean collidesWith(Character c) {
    return abs(pos.x - c.pos.x) < (w + c.w) / 2 &&
           abs(pos.y - c.pos.y) < (h + c.h) / 2;
  }
  
  void drawProjectile() {
    pushMatrix();
    translate(pos.x, pos.y);
    
    noStroke();
    // Muzzle glow
    fill(red(bulletColor), green(bulletColor), blue(bulletColor), 80);
    ellipse(0, 0, w * 2.5, h * 2.5);
    
    // Bullet body (pixel-art style)
    fill(bulletColor);
    rect(-w / 2, -h / 2, w, h);
    
    // Bright core
    fill(255, 255, 255, 180);
    rect(-w / 4, -h / 4, w / 2, h / 2);
    
    popMatrix();
  }
}
