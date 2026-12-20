import os
import pickle
import json

import networkx as nx
import matplotlib.pyplot as plt

# Cargamos datos
with open("RI.json", "r") as f:
    contidos = json.load(f)

# Lista de termos
termos = {elemento["termo"] for elemento in contidos}

# Montamos un grafo básico a partires do JSON
grafo = nx.Graph()
for elemento in contidos:
    termo = elemento["termo"]
    relacionadas = elemento["relacionadas"]
    grafo.add_node(termo)
    for relacionada in relacionadas:
        if relacionada in termos:
            grafo.add_edge(termo, relacionada)

# Agrupación automática de datos
comunidades = nx.community.louvain_communities(grafo.to_undirected(), seed=10)
for id, comunidade in enumerate(comunidades):
    for termo in comunidade:
        grafo.nodes[termo]["community"] = id


# Propiedades sobre a caracterización
# graos = dict(grafo.degree())
# minimo = min(graos.values())
# maximo = max(graos.values())
# cores = [(graos[nodo] - minimo) / (maximo - minimo) for nodo in grafo.nodes()]
cores = [grafo.nodes[node]["community"] for node in grafo.nodes]

# Gardamos as posicións en caché
if os.path.exists("posicions.pkl"):
    print("Cargando posicións empepinadas")
    with open("posicions.pkl", "rb") as f:
        posicions = pickle.load(f)
else:
    print("Calculando posicións")
    # Por si acaso, sacado da documentación de networkx
    H = nx.convert_node_labels_to_integers(grafo, label_attribute="node_label")
    # :NOTA: fai falla clonar pygraphviz e logo facer 'uv add pygraphviz@pygraphviz/'
    H_layout = nx.nx_agraph.graphviz_layout(
        H,
        prog="sfdp",
        args="-Noverlap=none, -Nbeautufy=true"
    )
    posicions = {H.nodes[n]["node_label"]: p for n, p in H_layout.items()}

    print("Empepinando posicions")
    with open("posicions.pkl", "wb") as f:
        pickle.dump(posicions, f)

nx.drawing.nx_pydot.write_dot(grafo, "dicionario/xerados/dot/grafo.dot")


##############################################################################
# Visualización

# Matplotlib ------------------------------------
ventana = plt.figure(figsize=(25, 25))
lenzo = ventana.add_subplot(
    1, 1, 1,
    facecolor="#eeeeee"
)
nx.draw_networkx_edges(
    grafo,
    pos=posicions,
    ax=lenzo,
    edge_color="gray",
    alpha=0.15,
    width=3
)
nx.draw_networkx_nodes(
    grafo,
    pos=posicions,
    ax=lenzo,
    node_size=30,
    alpha=0.9,
    node_color=cores,
    cmap=plt.cm.jet,
)
nx.draw_networkx_labels(
    grafo,
    pos=posicions,
    ax=lenzo,
)
ventana.savefig("dicionario/xerados/png/grafo.png")
