document.addEventListener('DOMContentLoaded', () => {
    const titleElement = document.getElementById('typewriter');
    const text = titleElement.innerText;
    titleElement.innerText = '';
    
    let i = 0;
    const typeWriter = () => {
        if (i < text.length) {
            titleElement.innerHTML += text.charAt(i);
            i++;
            setTimeout(typeWriter, 120); 
        } else {
            // Adds a blinking cursor effect at the end
            titleElement.innerHTML += '<span style="animation: blink 1s step-end infinite;">_</span>';
        }
    };
    
    // Start typing effect after a small delay
    setTimeout(typeWriter, 300);
});

// Inject cursor blink animation into the document
const style = document.createElement('style');
style.innerHTML = `
    @keyframes blink {
        0%, 100% { opacity: 1; }
        50% { opacity: 0; }
    }
`;
document.head.appendChild(style);