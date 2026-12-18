# def nodos:
#     .[]
#     | (.relacionadas | length) as $cantas_relacionadas
#     | (.termo | length) as $longo_termo
#     | "\(.termo | @json) [width=\(0.75 * ($longo_termo/2) + 0.05*($cantas_relacionadas)), height=\(0.75 * ($longo_termo/2) + 0.05*($cantas_relacionadas))];"
# ;

def nodos:
    .[]
    | (.relacionadas | length) as $cantas_relacionadas
    | (.termo | length) as $longo_termo
    | "\(.termo | @json);"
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
    "node[label=\"\", shape=circle, style=filled, fillcolor=gray, color=white, fontcolor=white, fontsize=20, fontname=\"Common Serif\"];",
    "edge[arrowhead=vee, arrowtail=inv, arrowsize=.6, color=gray];",
    (datos | nodos),
    (datos | vertices),
    "}"
;

json_a_dot(.)
