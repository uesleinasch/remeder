"""Mostra um quadro do mockup como especificação: regras CSS e elementos na ordem.

Uso: python3 tool/quadro.py docs/mockup/T6-Horarios.dc.html [--css]
"""
import re
import sys
from html.parser import HTMLParser

VAZIOS = {'br', 'img', 'input', 'meta', 'link'}


class Quadro(HTMLParser):
    def __init__(self):
        super().__init__()
        self.pilha = []
        self.linhas = []
        self.dentro = False

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == 'div' and 'ph' in a.get('class', '').split():
            self.dentro = True
        if not self.dentro or tag in VAZIOS:
            return
        self.pilha.append(tag)
        cls = a.get('class', '')
        estilo = a.get('style', '')
        rotulo = '.'.join(cls.split()) if cls else tag
        self.linhas.append('  ' * (len(self.pilha) - 1) + rotulo + (f'  {{{estilo}}}' if estilo else ''))

    def handle_endtag(self, tag):
        if self.dentro and tag not in VAZIOS and self.pilha:
            self.pilha.pop()
            if not self.pilha:
                self.dentro = False

    def handle_data(self, data):
        t = data.strip()
        if self.dentro and t:
            self.linhas.append('  ' * len(self.pilha) + f'"{t}"')


def main():
    caminho = sys.argv[1]
    html = open(caminho, encoding='utf-8').read()
    if '--css' in sys.argv:
        css = ' '.join(re.findall(r'<style[^>]*>(.*?)</style>', html, re.S))
        for regra in re.findall(r'[^{}]+\{[^}]*\}', re.sub(r'\s+', ' ', css)):
            if not regra.strip().startswith('@'):
                print(regra.strip())
        print('---')
    q = Quadro()
    q.feed(html)
    print('\n'.join(q.linhas))


if __name__ == '__main__':
    main()
