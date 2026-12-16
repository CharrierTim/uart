// MathJax Configuration
window.MathJax = {
    tex: {
        inlineMath: [["\\(", "\\)"]],
        displayMath: [["\\[", "\\]"]],
        processEscapes: true,
        processEnvironments: true
    },
    options: {
        ignoreHtmlClass: ".*|",
        processHtmlClass: "arithmatex"
    }
};

const drawioUrl = new URL("../uart.drawio", document.currentScript.src).href;

// Re-render diagrams and equations after instant navigation.
document$.subscribe(({ body }) => {
    if (window.GraphViewer) {
        for (const diagram of body.querySelectorAll("[data-drawio]")) {
            diagram.dataset.mxgraph = JSON.stringify({
                url: drawioUrl,
                pageId: diagram.dataset.drawio,
                toolbar: "tags zoom layers lightbox",
                "toolbar-position": "bottom",
                lightbox: "1",
                resize: "1",
                tooltips: "1",
                edit: "_blank",
                border: 5
            });
            diagram.classList.add("mxgraph");
            diagram.removeAttribute("data-drawio");
        }
        window.GraphViewer.processElements();
    }

    // Process WaveDrom
    if (window.WaveDrom) {
        window.WaveDrom.ProcessAll();
    }

    // Process MathJax
    if (window.MathJax && window.MathJax.typesetPromise) {
        window.MathJax.typesetPromise([body]).catch((err) => console.error('MathJax error:', err));
    }
});
