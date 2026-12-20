"""Gera assets/cmed.txt (EAN;PRODUTO;APRESENTAÇÃO) a partir da lista de preços da CMED.

    curl -LO https://dados.anvisa.gov.br/dados/TA_PRECO_MEDICAMENTO.csv
    python3 tool/cmed.py TA_PRECO_MEDICAMENTO.csv
"""
import csv
import re
import sys

linhas = csv.reader(open(sys.argv[1], encoding='utf-8-sig'), delimiter=';')
cab = next(linhas)
col = {n: i for i, n in enumerate(cab)}
tabela = {}
for r in linhas:
    produto = ' '.join(r[col['PRODUTO']].split())
    apresentacao = ' '.join(r[col['APRESENTAÇÃO']].split())
    for k in ('EAN 1', 'EAN 2', 'EAN 3'):
        ean = re.sub(r'\D', '', r[col[k]])
        if len(ean) in (8, 12, 13) and ean.strip('0'):
            tabela.setdefault(ean.zfill(13), f'{produto};{apresentacao}')
with open('assets/cmed.txt', 'w', encoding='utf-8') as f:
    f.writelines(f'{e};{v}\n' for e, v in sorted(tabela.items()))
print(len(tabela), 'códigos')
