# BrazilGenMap

**🌐 Idioma:** [English](README.md) | **Português (BR)**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Python 3.13](https://img.shields.io/badge/python-3.13-blue.svg)](https://www.python.org/)

Ferramentas para buscar metadados públicos no **SRA (Sequence Read Archive)**
do NCBI e analisar variantes genéticas fornecidas pelo pesquisador. O foco
principal é identificar dados relacionados a neoplasias e câncer associados a
instituições e pesquisas no Brasil.

---

## 📂 Estrutura do Repositório

- **search_SRA/** — Scripts Python para busca e recuperação de dados.
  - `searchSRA.py` — Faz buscas no NCBI combinando termos de doenças (ex:
    Cancer, Melanoma) com termos de localização/instituições brasileiras. Gera
    um CSV com os resultados.
  - `concat.py` — Processa o CSV do passo anterior para extrair os IDs únicos
    do SRA.
  - `querySRA.py` — Usa o `concat.py` para obter os IDs únicos e consulta a API
    do NCBI para baixar metadados detalhados de cada amostra.
- **results/** — Diretório de saída dos arquivos `.csv` gerados (ignorado pelo git).
- **alignment_and_QC/**
  - `controlQuality_and_alignment.sh` — Alinha as sequências dos dados brutos e realiza o controle de qualidade das amostras.
- **variant_calling/**
  - `deepvariant_calling` — Executa a chamada de variantes das amostras alinhadas através da ferramenta DeepVariant.
  - `mpileup` — Mpileup, uma ferramenta de linha de comando do SAMtools, fornece um relatório sobre a cobertura das reads mapeadas.
- **annotation/**
  - `annotation_pipeline` — Uma pipeline customizada para anotação funcional dos VCFs gerados.
- **genomic_mapping/** — `gene_lists_analysis` compara variantes com listas de genes. `enrichment_analysis` avalia o enriquecimento de vias do MSigDB.
- **[genes_lists/](genes_lists/README.md)** — Formato, fontes e condições de uso das listas locais.
- **relatedness_analysis/** — `king` estima parentesco a partir de um VCF com várias amostras.
- **environment.genomics.yml** — Ambiente Conda para os dois scripts R e o KING.
- **environment.yml** — Definição do ambiente Conda.
- **.env.example** — Modelo das variáveis de ambiente necessárias.

---

## 🚀 Instalação e Configuração da Etapa "search_SRA"

### 1. Pré-requisitos
Tenha o [Anaconda](https://www.anaconda.com/) ou
[Miniconda](https://docs.conda.io/en/latest/miniconda.html) instalado.

### 2. Abrir o projeto

Se recebeu o ZIP do código, extraia o conteúdo, entre na pasta BrazilGenMap
e pule a clonagem. Um clone do Git inclui versões anteriores.

Para clonar o repositório, execute

```bash
git clone https://github.com/Julio-CSilva/BrazilGenMap.git
cd BrazilGenMap
```

### 3. Criar o ambiente Conda
Use o arquivo `environment.yml` para criar o ambiente com todas as dependências
(BioPython, Pandas, etc.):

```bash
conda env create -f environment.yml
conda activate BrazilGenMap
```

### 4. Configurar variáveis de ambiente (`.env`)
Os scripts leem a configuração de um arquivo `.env`. Copie o modelo e preencha
com seus próprios valores:

```bash
cp .env.example .env
```

| Variável | Obrigatória | Descrição |
| --- | --- | --- |
| `NCBI_EMAIL` | ✅ | E-mail de contato exigido pela API Entrez do NCBI. |
| `NCBI_API_KEY` | ⬜ opcional | Chave da API do NCBI. Aumenta o limite de 3 para 10 requisições/segundo. [Gere a sua aqui](https://www.ncbi.nlm.nih.gov/account/settings/). |
| `OUTPUT_FILE_LIST_SRA` | ✅ | Caminho onde `searchSRA.py` grava os resultados e `concat.py` os lê. |
| `OUTPUT_FILE_LIST_METADATA` | ✅ | Caminho onde `querySRA.py` grava os metadados extraídos. |

Exemplo de `.env`:

```env
NCBI_EMAIL=seu_email@exemplo.com
NCBI_API_KEY=sua_chave_api_ncbi
OUTPUT_FILE_LIST_SRA=results/resultados_busca_sra.csv
OUTPUT_FILE_LIST_METADATA=results/sra_metadata.csv
```

> ⚠️ **Nunca faça commit do arquivo `.env`.** Ele está no `.gitignore` e contém
> sua chave de API pessoal. Caso uma chave seja exposta, revogue-a e gere outra
> nas configurações da sua conta NCBI.

---

## 🛠️ Como Executar

Execute os passos do SRA a partir da raiz do projeto.

### Passo 1 — Buscar IDs no SRA
O `searchSRA.py` combina termos de doença × instituição × organismo e salva os
resultados.

```bash
python search_SRA/searchSRA.py
```
**Saída:** um CSV (definido em `OUTPUT_FILE_LIST_SRA`) com as buscas e os IDs
encontrados.

### Passo 2 — Processar IDs e extrair metadados
O `querySRA.py` usa o `concat.py` para obter os IDs únicos e busca seus
metadados.

```bash
python search_SRA/querySRA.py
```
**Saída:** um CSV (definido em `OUTPUT_FILE_LIST_METADATA`) com informações
detalhadas como BioProject, organismo, estratégia de biblioteca, centro
submissor, título do estudo, etc.

### (Opcional) Inspecionar IDs únicos
Para apenas listar os IDs únicos encontrados, sem buscar metadados:

```bash
python search_SRA/concat.py
```

---

## 📋 Detalhes dos Scripts

### `searchSRA.py`
Consulta o banco `sra` via `Bio.Entrez`. Itera sobre as listas `termos_doencas`
e `termos_localizacao` para encontrar submissões brasileiras relevantes. Define
os identificadores `email`, `api_key` e `tool` recomendados pelo NCBI.

### `concat.py`
Lê a saída do passo anterior, separa os IDs agrupados por ponto e vírgula,
remove duplicatas e retorna uma lista limpa de inteiros. Expõe uma única função
`concat()`, podendo ser importado sem efeitos colaterais.

### `querySRA.py`
Script principal de recuperação:
1. Carrega os IDs via `concat.py`.
2. Faz uma requisição `efetch` ao NCBI para cada ID (com timeout de rede e
   controle de taxa).
3. Faz o parsing do XML retornado para extrair atributos específicos.
4. Salva tudo em um CSV consolidado.

---

## Mapeamento genômico e parentesco

Essas análises são independentes da busca no SRA. Na raiz do projeto,
crie o ambiente, ajuste os caminhos para arquivos autorizados e escolha
o comando da análise desejada. O último argumento é o diretório de saída
(opcional, padrão `results/`). Cada execução grava em uma nova subpasta privada.

```bash
conda env create -f environment.genomics.yml
conda activate BrazilGenMap-genomics

Rscript --vanilla genomic_mapping/gene_lists_analysis ../private/my_variants.xlsx genes_lists/local results
Rscript --vanilla genomic_mapping/enrichment_analysis ../private/my_variants.xlsx results
bash relatedness_analysis/king ../private/variants.vcf.gz results
```

- **Listas de genes.** A primeira aba deve ter `CHROM` (ou `#CHROM`), `POS`,
  `REF` (ou `REF...4`), `ALT` e `Gene.refGene`, com um símbolo por linha.
  Use as [três listas locais](genes_lists/README.md). O UpSetR conta variantes
  distintas por coordenadas e alelos e salva as interseções em `Rplot.png`.
- **Enriquecimento.** Basta a coluna `Gene.refGene`. O msigdbr pode baixar a
  coleção humana H do MSigDB no primeiro uso. A análise ocorre localmente
  com clusterProfiler, corte de 0,05 e ajuste de Benjamini–Hochberg.
  O gráfico `enrichment_hallmark.png` só é gerado quando há vias significativas.
- **Parentesco.** Use VCF ordenado com pelo menos duas amostras.
  BCFtools e Tabix filtram e indexam SNPs bialélicos dos autossomos
  `1–22` ou `chr1–chr22`. Sem pedigree de entrada, o PLINK 2 usa cada ID
  de amostra também como ID de família. O KING calcula parentesco
  (`result_king.kin0`) e pode omitir segmentos IBD em grupos pequenos.

---

## 🔐 Segurança e Boas Práticas

- Execute `bash tests/check_privacy.sh` em um clone Git para testar as regras de exclusão.
- **Segredos fora do git.** As credenciais ficam apenas no `.env`, ignorado
  pelo git. O repositório fornece o modelo `.env.example` no lugar.
- **Controle de taxa.** Os scripts respeitam os limites do NCBI (3 req/s sem
  chave; até 10 req/s com chave) para evitar bloqueios.
- **Timeouts de rede.** As requisições HTTP usam timeout explícito para que uma
  conexão travada não congele a execução.
- **Fonte de dados confiável.** O XML é processado apenas a partir das respostas
  do NCBI. Se adaptar estes scripts para processar XML de fontes não confiáveis,
  considere usar [`defusedxml`](https://pypi.org/project/defusedxml/) para
  mitigar ataques baseados em XML.
- A etapa SRA consulta metadados públicos. VCFs, planilhas de variantes,
  arquivos do PLINK e relatórios de parentesco podem revelar dados pessoais
  e genéticos. Mantenha as entradas em armazenamento privado fora do repositório.
- Restrinja o acesso às saídas, inclusive gráficos, índices e logs. O
  `.gitignore` reduz inclusões acidentais. Ele não protege arquivos já
  versionados nem impede o envio de uma pasta compactada.
- Para divulgar o código, revise os arquivos selecionados e exclua `.git/`,
  credenciais, planilhas e resultados. Versões antigas podem conservar
  metadados pessoais e listas de terceiros mesmo após um novo commit.
  Consulte a [orientação do GitHub sobre o histórico](https://docs.github.com/pt/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository).

---

## 🤝 Contribuindo

Contribuições são bem-vindas! Sinta-se à vontade para abrir uma issue ou um
pull request.

## 📄 Licença

O código do projeto está licenciado sob a [Licença MIT](LICENSE).
