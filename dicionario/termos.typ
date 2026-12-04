#set text(font: "Common Serif")
#show math.equation: set text(font: "Libertinus Math")
#set par(justify: true)
#show link: it => {
    // obtemos cantos destinos ten o ligazón
    let n = query(it.dest).len()
    if n == 1      { text(fill: rgb("#000000"), it) }           // o termo está unha vez
    else if n == 0 { text(fill: rgb("#AA0000"), str(it.dest)) } // o termo non está (ou está mal escrito)
    else if n > 1  { text(fill: rgb("#00AA00"), str(it.dest)) } // está máis dunha vez
}
#show: columns

#let termos = json("/xerados/json/termos.json")

#for termo in termos {
    box[#move(dx: -1em, [#heading(depth: 3, termo.termo)#label(termo.termo)])]
    let acepcions = termo.acepcions
    for (i, acepcion) in acepcions.enumerate(start: 1) {
        if acepcions.len() > 1 { strong[#i.] }
        eval(acepcion.definicion, mode: "markup")
    }
    linebreak()
    [*Véxase*: #termo.relacionadas.map(r => link(label(r), r)).join("; ")]
    linebreak()
}
