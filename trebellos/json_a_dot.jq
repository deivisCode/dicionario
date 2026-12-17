def nodos:
    .[]
    | (.relacionadas | length) as $cantas_relacionadas
    | (.termo | length) as $longo_termo
    | "\(.termo | @json) [width=\(0.75 * ($longo_termo/2) + 0.15*($cantas_relacionadas/5)), height=\(0.75 * ($longo_termo/2) + 0.15*($cantas_relacionadas/5))];"
;

def vertices:
    .[]
    | "\(.termo | @json) -> \(.relacionadas[] | @json);"
;


def json_a_dot(datos):
    "digraph G {",
    "layout=sfdp;",
    "beautify=true;",
    "overlap=false;",
    "smoothing=avg_distance;",
    "outputorder=edgesfirst;",
    "node[style=filled, fillcolor=white, color=black, fontcolor=black, fontsize=10, fontname=\"Common Serif\"];",
    "edge[arrowhead=vee, arrowtail=inv, arrowsize=.6, color=gray];",
    (datos | nodos),
    (datos | vertices),
    "}"
;

json_a_dot(.)
