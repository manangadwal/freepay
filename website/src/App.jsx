import React, { useEffect } from 'react';
import './index.css';

function App() {
  useEffect(() => {
    // Add particle effect or something simple
    const handleScroll = () => {
      const els = document.querySelectorAll('.animate-on-scroll');
      els.forEach((el) => {
        const rect = el.getBoundingClientRect();
        if (rect.top < window.innerHeight - 100) {
          el.classList.add('slide-up');
        }
      });
    };
    
    window.addEventListener('scroll', handleScroll);
    handleScroll();
    return () => window.removeEventListener('scroll', handleScroll);
  }, []);

  return (
    <>
      <nav className="nav">
        <div className="nav-logo">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
            <polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"></polygon>
          </svg>
          FreePay
        </div>
        <div className="nav-links">
          <button className="btn-secondary" onClick={() => window.scrollTo(0, document.getElementById('features').offsetTop)}>Features</button>
          <button className="btn-primary">Get App</button>
        </div>
      </nav>

      <main>
        <section className="hero">
          <div className="floating-circle circle-1"></div>
          <div className="floating-circle circle-2"></div>
          
          <div className="hero-content fade-in">
            <h1 className="hero-title">Offline UPI Payments, <br/>Reimagined.</h1>
            <p className="hero-subtitle">
              Make UPI payments using USSD without any internet connection. Fast, secure, and always reliable.
            </p>
            <div className="hero-cta">
              <button className="btn-primary">
                Download FreePay
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                  <path d="M5 12h14"></path>
                  <path d="M12 5l7 7-7 7"></path>
                </svg>
              </button>
              <button className="btn-secondary">View Documentation</button>
            </div>
          </div>
        </section>

        <section id="features" className="features">
          <h2 className="section-title animate-on-scroll">Why Choose FreePay?</h2>
          <div className="features-grid">
            
            <div className="feature-card animate-on-scroll">
              <div className="feature-icon">✨</div>
              <h3 className="feature-title">No Internet Required</h3>
              <p className="feature-desc">Utilizing built-in *99# USSD services, FreePay powers your transactions seamlessly even when you are fully offline.</p>
            </div>
            
            <div className="feature-card animate-on-scroll">
              <div className="feature-icon">🚀</div>
              <h3 className="feature-title">Lightning Fast</h3>
              <p className="feature-desc">Scan, type, and pay without waiting for the network to load. The app is optimized for speed and reliability.</p>
            </div>
            
            <div className="feature-card animate-on-scroll">
              <div className="feature-icon">🔒</div>
              <h3 className="feature-title">Bank Grade Security</h3>
              <p className="feature-desc">Powered by your telecom provider and NPCI, USSD transactions are highly secure and require your UPI PIN.</p>
            </div>
            
            <div className="feature-card animate-on-scroll">
              <div className="feature-icon">📱</div>
              <h3 className="feature-title">Beautifully Minimal</h3>
              <p className="feature-desc">Designed with Space Grotesk and a high-contrast mono theme, the app feels premium and removes all unnecessary clutter.</p>
            </div>

            <div className="feature-card animate-on-scroll">
              <div className="feature-icon">🌐</div>
              <h3 className="feature-title">Bilingual Support</h3>
              <p className="feature-desc">Switch between English and Hindi instantly to make payments in your preferred language seamlessly.</p>
            </div>

            <div className="feature-card animate-on-scroll">
              <div className="feature-icon">🧾</div>
              <h3 className="feature-title">Offline History</h3>
              <p className="feature-desc">Track every transaction locally and share beautiful digital receipts even while your phone is offline.</p>
            </div>
            
          </div>
        </section>

        <section className="demo-section">
          <div className="demo-visual animate-on-scroll">
            <div className="phone-mockup">
              <div className="phone-nav">
                <span style={{fontWeight: 900}}>FreePay</span>
                <span style={{fontSize: '0.8rem'}}>English</span>
              </div>
              <div className="phone-body">
                <div className="qr-placeholder"></div>
                <h3 style={{fontWeight: 900, fontSize: '1.5rem', marginBottom: '1rem'}}>Scan to Pay</h3>
                <p style={{color: 'var(--color-gray-500)', fontSize: '0.8rem'}}>Point camera at any UPI QR code</p>
                <div style={{
                  background: '#000', 
                  color: '#fff', 
                  padding: '1rem', 
                  marginTop: '2rem',
                  fontWeight: 'bold'
                }}>
                  Use Camera
                </div>
              </div>
            </div>
          </div>
          <div className="demo-text animate-on-scroll">
            <h2 className="section-title" style={{textAlign: 'left', fontSize: 'clamp(2rem, 5vw, 3rem)'}}>Experience True Financial Freedom.</h2>
            <p style={{color: 'var(--color-gray-500)', fontSize: '1.25rem', marginBottom: '2rem'}}>
              Gone are the days of worrying about cellular reception when you need to make a payment. FreePay integrates directly with your phone's native USSD capabilities to complete transactions anywhere, anytime.
            </p>
            <ul style={{listStyle: 'none', display: 'flex', flexDirection: 'column', gap: '1rem'}}>
              <li style={{display: 'flex', gap: '1rem', alignItems: 'center', fontSize: '1.1rem'}}>
                <span style={{background: '#000', color: '#fff', width: '24px', height: '24px', display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 'bold'}}>1</span>
                Scan any UPI QR Code
              </li>
              <li style={{display: 'flex', gap: '1rem', alignItems: 'center', fontSize: '1.1rem'}}>
                <span style={{background: '#000', color: '#fff', width: '24px', height: '24px', display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 'bold'}}>2</span>
                Enter the amount
              </li>
              <li style={{display: 'flex', gap: '1rem', alignItems: 'center', fontSize: '1.1rem'}}>
                <span style={{background: '#000', color: '#fff', width: '24px', height: '24px', display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 'bold'}}>3</span>
                Enter UPI PIN via secure USSD prompt
              </li>
              <li style={{display: 'flex', gap: '1rem', alignItems: 'center', fontSize: '1.1rem'}}>
                <span style={{background: '#000', color: '#fff', width: '24px', height: '24px', display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 'bold'}}>4</span>
                Payment successful! Get a digital receipt.
              </li>
            </ul>
          </div>
        </section>
      </main>

      <footer className="footer">
        <div className="footer-content">
          <div className="footer-logo">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" style={{verticalAlign: 'middle', marginRight: '8px'}}>
              <polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"></polygon>
            </svg>
            FreePay
          </div>
          <p style={{opacity: 0.8}}>© {new Date().getFullYear()} FreePay Inc. All rights reserved.</p>
          <div className="footer-links">
            <a href="#privacy">Privacy Policy</a>
            <a href="#terms">Terms of Service</a>
            <a href="#support">Support</a>
          </div>
        </div>
      </footer>
    </>
  );
}

export default App;
