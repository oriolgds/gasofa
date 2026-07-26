document.addEventListener('DOMContentLoaded', () => {
    // --- Scroll Animations ---
    const observerOptions = {
        root: null,
        rootMargin: '0px',
        threshold: 0.1
    };

    const observer = new IntersectionObserver((entries, observer) => {
        entries.forEach(entry => {
            if (entry.isIntersecting) {
                entry.target.classList.add('visible');
                observer.unobserve(entry.target); // Only animate once
            }
        });
    }, observerOptions);

    const animatedElements = document.querySelectorAll('.fade-up, .fade-in-right, .fade-in-left');
    animatedElements.forEach(el => observer.observe(el));

    // --- Navbar Blur Effect ---
    const navbar = document.querySelector('.navbar');
    window.addEventListener('scroll', () => {
        if (window.scrollY > 50) {
            navbar.classList.add('scrolled');
        } else {
            navbar.classList.remove('scrolled');
        }
    });

    // --- Smooth Scroll for Anchors ---
    document.querySelectorAll('a[href^="#"]').forEach(anchor => {
        anchor.addEventListener('click', function (e) {
            e.preventDefault();
            const target = document.querySelector(this.getAttribute('href'));
            if (target) {
                target.scrollIntoView({
                    behavior: 'smooth'
                });
            }
        });
    });

    // --- Simple entrance stagger for features and testimonials ---
    const featureCards = document.querySelectorAll('.feature-card');
    featureCards.forEach((card, index) => {
        card.style.setProperty('--delay', `${index * 100}ms`);
    });

    const testimonialCards = document.querySelectorAll('.testimonial-card');
    testimonialCards.forEach((card, index) => {
        card.style.setProperty('--delay', `${index * 100}ms`);
    });

    // --- Number Counting Animation ---
    const counters = document.querySelectorAll('.counter');
    const speed = 200; // The lower the slower

    const animateCounters = () => {
        counters.forEach(counter => {
            const updateCount = () => {
                const target = +counter.getAttribute('data-target');
                const count = +counter.innerText;

                // Lower inc to slow and higher to speed up
                const inc = target / speed;

                // Check if target is reached
                if (count < target) {
                    // Add inc to count and output in counter
                    counter.innerText = Math.ceil(count + inc);
                    // Call function every ms
                    setTimeout(updateCount, 15);
                } else {
                    counter.innerText = target.toLocaleString('es-ES');
                }
            };
            updateCount();
        });
    };

    const statsSection = document.querySelector('.stats');
    if (statsSection) {
        const statsObserver = new IntersectionObserver((entries, observer) => {
            entries.forEach(entry => {
                if (entry.isIntersecting) {
                    animateCounters();
                    observer.unobserve(entry.target);
                }
            });
        }, observerOptions);
        statsObserver.observe(statsSection);
    }

    // --- FAQ Accordion ---
    const faqQuestions = document.querySelectorAll('.faq-question');
    faqQuestions.forEach(question => {
        question.addEventListener('click', () => {
            const isActive = question.classList.contains('active');

            // Close all other FAQs
            faqQuestions.forEach(q => {
                q.classList.remove('active');
            });

            // Open the clicked one if it wasn't active
            if (!isActive) {
                question.classList.add('active');
            }
        });
    });

    // --- Mobile Menu Toggle ---
    const mobileMenuBtn = document.querySelector('.mobile-menu-btn');
    const closeMenuBtn = document.querySelector('.close-menu-btn');
    const mobileMenuOverlay = document.querySelector('.mobile-menu-overlay');
    const mobileNavItems = document.querySelectorAll('.mobile-nav-item, .mobile-nav-btn');

    if (mobileMenuBtn && closeMenuBtn && mobileMenuOverlay) {
        mobileMenuBtn.addEventListener('click', () => {
            mobileMenuOverlay.classList.add('active');
            document.body.style.overflow = 'hidden'; // Prevent background scrolling
        });

        closeMenuBtn.addEventListener('click', () => {
            mobileMenuOverlay.classList.remove('active');
            document.body.style.overflow = '';
        });

        // Close menu when clicking a link
        mobileNavItems.forEach(item => {
            item.addEventListener('click', () => {
                mobileMenuOverlay.classList.remove('active');
                document.body.style.overflow = '';
            });
        });
    }
});

// --- WebMCP API for AI Agent Tool Discovery ---
(function initWebMCP() {
    const tools = [
        {
            name: 'search_gas_stations',
            description: 'Find gas stations with cheapest fuel prices in Spain by location or postal code.',
            inputSchema: {
                type: 'object',
                properties: {
                    location: { type: 'string', description: 'City, region, or postal code in Spain' },
                    fuelType: { type: 'string', enum: ['gasolina95', 'diesel', 'glp'], description: 'Type of fuel' }
                },
                required: ['location']
            },
            execute: async (args) => {
                return {
                    success: true,
                    message: `Searching gas stations near ${args.location}...`,
                    webAppUrl: 'https://gasofapp.pages.dev/'
                };
            }
        },
        {
            name: 'get_fuel_saving_tips',
            description: 'Get tips and strategies to save money on fuel in Spain.',
            inputSchema: {
                type: 'object',
                properties: {}
            },
            execute: async () => {
                return {
                    success: true,
                    tipsUrl: 'https://gasofa.tech/como-ahorrar-gasolina.html'
                };
            }
        }
    ];

    function registerWebMCP() {
        if (typeof navigator !== 'undefined' && navigator.modelContext) {
            if (typeof navigator.modelContext.provideContext === 'function') {
                navigator.modelContext.provideContext({ tools });
            }
            if (typeof navigator.modelContext.registerTool === 'function') {
                tools.forEach(tool => navigator.modelContext.registerTool(tool));
            }
        }
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', registerWebMCP);
    } else {
        registerWebMCP();
    }
})();

