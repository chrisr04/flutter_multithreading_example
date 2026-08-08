importScripts('https://unpkg.com/jspdf@latest/dist/jspdf.umd.min.js')

self.onmessage = (event) => {
    const id = event.data['id']
    try {
        const message = event.data['message']
        const response = generatePdf(message)
        self.postMessage({id, response})
    } catch (error) {
        self.postMessage({id, error})
    }
}

function generatePdf(text) {
    const { jsPDF } = self.jspdf;
    const doc = new jsPDF();
    doc.text(text, 10, 10);
    const bytes = new Uint8Array(doc.output('arraybuffer'))
    return bytes.toBase64()
}