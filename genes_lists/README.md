# Listas de referência / Reference lists

## Português

Guarde os três arquivos Excel em `genes_lists/local/` ou forneça um diretório
privado ao script. Eles ficam fora da distribuição do código. Use uma linha
por símbolo na coluna A da primeira aba. O script normaliza maiúsculas e
espaços externos. Prepare as listas de acordo com a versão e a seleção do
seu estudo. As bases completas podem produzir resultados diferentes dos
subconjuntos usados originalmente.

| Arquivo | Linhas iniciais ignoradas | Referência e seleção original |
| --- | --- | --- |
| `oncogenes.xlsx` | 1 cabeçalho | 72 entradas de [ONGene](https://doi.org/10.1016/j.jgg.2016.12.004) |
| `suppressors.xlsx` | 1 cabeçalho | 243 entradas de [TSGene](https://doi.org/10.1093/nar/gks937) |
| `hallmarks.xlsx` | 1 título e 1 cabeçalho | 1.558 linhas, 21 vias de NanoString, [dados suplementares 1](https://doi.org/10.1038/s41467-020-16293-7) |

As páginas de [ONGene](https://bioinfo-minzhao.org/ongene/download.html)
e [TSGene](https://bioinfo.uth.edu/TSGene/download.cgi) permitem uso acadêmico
e orientam contato para uso comercial. Não foi confirmada autorização geral
para redistribuir os recortes. O [artigo sobre as vias](https://pmc.ncbi.nlm.nih.gov/articles/PMC7228928/)
usa [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Confira os
créditos de terceiros e os termos de cada conjunto antes de repassá-lo.
A licença MIT do código não concede direitos sobre as listas.

## English

Keep authorized copies in `genes_lists/local/` or pass a private directory.
Use the filenames above and one gene symbol per row in column A of the
first worksheet. Include one header row for oncogenes and suppressors,
and a title plus a header row for hallmarks. The reader trims whitespace
and normalizes case. Document the release and selection used in your study.
The full databases may differ from the original subsets in the table.

The ONGene and TSGene download pages linked above allow academic use
and request contact for commercial use. General redistribution rights for
these subsets have not been confirmed. The linked article is licensed under
CC BY 4.0. Review third-party credits and each dataset's terms before
sharing. The MIT license covers the code. Reference data are excluded from
the code distribution.
