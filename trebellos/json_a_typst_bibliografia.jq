def filtro:
    [.[].acepcions[] | .lingua.gl.Fontes[]] | unique[]
    | "#fonte(\(. | @json))"
;

def json_a_bibliografia(datos):
    "#import(\"/funcions.typ\"): *\n",
    (datos | filtro)
;

json_a_bibliografia(.)
