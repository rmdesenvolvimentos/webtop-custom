#!/bin/bash
# Webtop: idioma pt-BR + Thunar turbinado (miniaturas, acoes, favoritos, lista detalhada)
# Persistente: escreve em /config (volume) e roda a cada boot do container.
set -u
CFG=/config
mkdir -p "$CFG/.config/Thunar" "$CFG/.config/gtk-3.0" "$CFG/.config/xfce4/xfconf/xfce-perchannel-xml"
for f in "$CFG/.xprofile" "$CFG/.profile"; do
  touch "$f"
  grep -q 'LANG=pt_BR' "$f" 2>/dev/null || cat >> "$f" <<'EOF'
export LANG=pt_BR.UTF-8
export LANGUAGE=pt_BR:pt
export LC_ALL=pt_BR.UTF-8
EOF
done
echo 'pt_BR' > "$CFG/.config/user-dirs.locale" 2>/dev/null || true
cat > "$CFG/.config/Thunar/uca.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<actions>
<action>
	<icon>utilities-terminal</icon>
	<name>Abrir terminal aqui</name>
	<submenu></submenu>
	<unique-id>dev-20261218-1</unique-id>
	<command>exo-open --working-directory %f --launch TerminalEmulator</command>
	<description>Abre o terminal nesta pasta</description>
	<range></range>
	<patterns>*</patterns>
	<startup-notify/>
	<directories/>
</action>
<action>
	<icon>edit-rename</icon>
	<name>Renomear em lote...</name>
	<submenu></submenu>
	<unique-id>dev-20261218-2</unique-id>
	<command>thunar --bulk-rename %F</command>
	<description>Renomeia varios arquivos de uma vez</description>
	<range></range>
	<patterns>*</patterns>
	<startup-notify/>
	<directories/>
	<audio-files/>
	<image-files/>
	<other-files/>
	<text-files/>
	<video-files/>
</action>
<action>
	<icon>edit-copy</icon>
	<name>Copiar caminho</name>
	<submenu></submenu>
	<unique-id>dev-20261218-3</unique-id>
	<command>sh -c 'printf %s "$1" | xclip -selection clipboard' sh %f</command>
	<description>Copia o caminho completo do arquivo/pasta</description>
	<range></range>
	<patterns>*</patterns>
	<startup-notify/>
	<directories/>
	<audio-files/>
	<image-files/>
	<other-files/>
	<text-files/>
	<video-files/>
</action>
</actions>
EOF
BM="$CFG/.config/gtk-3.0/bookmarks"
touch "$BM"
add_bm() { grep -qF "$1" "$BM" 2>/dev/null || echo "$1 $2" >> "$BM"; }
add_bm 'file:///DATA' 'Disco Local (D:)'
add_bm 'file:///DATA/Alta-Dev' 'Alta-Dev'
add_bm 'file:///DATA/Canal%20A%20Anatomia%20do%20Colapso' 'A Anatomia do Colapso'
add_bm 'file:///DATA/Canal%20Biblia%20Em%20Fogo' 'Biblia em Fogo'
add_bm 'file:///DATA/Canal%20Empires%20of%20Illusion' 'Empires of Illusion'
add_bm 'file:///DATA/O%20Peso%20das%20Coroas' 'O Peso das Coroas'
python3 - <<'PYEOF'
import xml.etree.ElementTree as ET, os
p = '/config/.config/xfce4/xfconf/xfce-perchannel-xml/thunar.xml'
props = {
 'default-view': ('string','ThunarDetailsView'),
 'last-view': ('string','ThunarDetailsView'),
 'last-details-view-visible-columns': ('string','THUNAR_COLUMN_NAME,THUNAR_COLUMN_SIZE,THUNAR_COLUMN_DATE_MODIFIED,THUNAR_COLUMN_TYPE'),
 'last-details-view-column-order': ('string','THUNAR_COLUMN_NAME,THUNAR_COLUMN_SIZE,THUNAR_COLUMN_DATE_MODIFIED,THUNAR_COLUMN_TYPE'),
 'misc-open-new-window-as-tab': ('bool','true'),
 'misc-thumbnail-mode': ('string','THUNAR_THUMBNAIL_MODE_ALWAYS'),
 'misc-thumbnail-max-file-size': ('uint64','0'),
 'misc-image-preview-mode': ('string','THUNAR_IMAGE_PREVIEW_MODE_EMBEDDED'),
}
if os.path.exists(p):
    tree = ET.parse(p); root = tree.getroot()
else:
    root = ET.Element('channel', {'name':'thunar','version':'1.0'}); tree = ET.ElementTree(root)
for name,(typ,val) in props.items():
    el = root.find(f"property[@name='{name}']")
    if el is None:
        el = ET.SubElement(root,'property',{'name':name})
    el.set('type',typ); el.set('value',val)
tree.write(p, encoding='UTF-8', xml_declaration=True)
PYEOF
chown -R abc:abc "$CFG/.config/Thunar" "$CFG/.config/gtk-3.0" "$CFG/.xprofile" "$CFG/.profile" 2>/dev/null || true
echo '[thunar-ptbr] Idioma pt-BR, acoes, favoritos e lista detalhada aplicados.'
