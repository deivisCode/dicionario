SHELL := bash

.PHONY: filtrar contar termos borrador validar vocabulario snl grafo pgrafo
.PRECIOUS: dicionario/xerados/html/dicionario.html

METODO := compile
DEPENDENCIAS_PDF := \
	RI.json                                  \
	dicionario/xerados/typst/termos.typ      \
	dicionario/xerados/typst/vocabulario.typ \
	dicionario/fontes/*                      \
	dicionario/figuras/*                     \
	dicionario/partes/*                      \
	dicionario/funcions.typ                  \
	dicionario/datos.typ                     \
	dicionario/dicionario.typ
OPCIONS_PDF := \
	--pdf-tagged=true             \
	--diagnostic-format=short     \
	--ignore-system-fonts         \
	--ignore-embedded-fonts       \
	--font-path=dicionario/fontes \
	--root=dicionario/            \
	--format=pdf                  \
	--features=html,bundle
OPCIONS_BORRADOR := \
	--pdf-tagged=false     \
	--pretty               \
	--root=dicionario/     \
	--features=html,bundle \
	--format=bundle


# Xera o dicionario en formato PDF en 'dicionario/xerados/pdf/'
# Pode usarse 'make pdf METODO=watch' para aprobeitar a compilación continuada
pdf: dicionario/xerados/pdf/dicionario.pdf
dicionario/xerados/pdf/dicionario.pdf: $(DEPENDENCIAS_PDF)
	@echo -e "\n\033[32mCompilando o PDF\033[0m"
	$(shell mkdir -p dicionario/xerados/pdf)
	typst $(METODO) $(OPCIONS_PDF) dicionario/dicionario.typ dicionario/xerados/pdf/dicionario.pdf


# Xera os termos do dicionario en formato Typst, a partir do JSON
termos: dicionario/xerados/typst/termos.typ
dicionario/xerados/typst/termos.typ: RI.json trebellos/json_a_typst_termos.jq
	@echo -e "\n\033[32mXerando os Termos\033[0m"
	$(shell mkdir -p dicionario/xerados/typst)
	jq -r -f trebellos/json_a_typst_termos.jq $< > dicionario/xerados/typst/termos.typ


# Xera os contidos do vocabulario trilingüe en formato Typst, a partir do JSON
vocabulario: dicionario/xerados/typst/vocabulario.typ
dicionario/xerados/typst/vocabulario.typ: RI.json trebellos/json_a_typst_vocabulario.jq
	@echo -e "\n\033[32mXerando o Vocabulario\033[0m"
	$(shell mkdir -p dicionario/xerados/typst)
	jq -r -f trebellos/json_a_typst_vocabulario.jq $< > dicionario/xerados/typst/vocabulario.typ


# Xera continuamente un BORRADOR dos contidos en formato HTML, en 127.0.0.1:3000/dicionario.html
# Compila dicionario.typ e xera directorio dicionario/xerados/html
borrador:
	typst watch  $(OPCIONS_BORRADOR) dicionario/dicionario.typ dicionario/xerados/html


# Devolve información variada dos termos
contar:
	@jq -r -f trebellos/contar.jq RI.json


# Valida o JSON usando o esquema
validar:
	uv run trebellos/validador_json.py RI.json


# Unha regra para devolvernos un YAML dunha letra específica, para poder
# mandarlle os contidos ao SNL. Por defecto, a letra escollida é a A, pero
# podemos consultar outra con 'LETRA=x'.
# :NOTA: si, é un lio mesturar 'jq' con 'yq', pero non vin alternativa
ifeq ($(LETRA), )
LETRA := a
endif

# :FACER: tal vez estaría ben facer isto para TODAS as letras, e devolver un ficheiro por cada unha
snl:
	@echo -e "\033[32mTermos da letra $(LETRA) en formato YAML en dicionario/xerados/yaml\033[0m"
	$(shell mkdir -p dicionario/xerados/yaml)
	jq --arg LETRA $(LETRA) -f trebellos/json_a_letra.jq RI.json | yq -Poy '.' > dicionario/xerados/yaml/$(LETRA).yaml


# https://graphviz.org/Gallery/undirected/gd_1994_2007.html
grafo: dicionario/xerados/svg/grafo.svg
dicionario/xerados/svg/grafo.svg: dicionario/xerados/dot/grafo.dot
	$(shell mkdir -p dicionario/xerados/svg)
	sfdp dicionario/xerados/dot/grafo.dot \
	| cluster -C9 \
	| gvmap -e \
	| neato -Ecolor="#ff000000" -n2 \
	| dot -Tsvg > dicionario/xerados/svg/grafo.svg
dicionario/xerados/dot/grafo.dot: RI.json
	$(shell mkdir -p dicionario/xerados/dot)
	jq -r -f trebellos/json_a_dot.jq RI.json > dicionario/xerados/dot/grafo.dot


pgrafo: dicionario/xerados/svg/pgrafo.svg
dicionario/xerados/svg/pgrafo.svg: RI.json trebellos/grafo.py
	$(shell mkdir -p dicionario/xerados/png)
	uv run trebellos/grafo.py


# Filtrar os ficheiros XML orixinais e xerar un JSON (agora mesmo non se usa para nada)
filtrar:
	uv run trebellos/filtro_XML_JSON/filtro_XML_JSON.py
	uv run trebellos/validador_json.py trebellos/filtro_XML_JSON/xerados/RI.json


# Eliminar os ficheiros produto da compilación
limpar:
	rm -rf dicionario/xerados/
	rm -rf trebellos/filtro_XML_JSON/xerados/
