import re
p = r'tools/gen_helper.py'
s = open(p, encoding='utf-8').read()
s = s.replace('if ("I4".equals(req) || "V245".equals(req) || "I7".equals(req)) {{', 'if ("I4".equals(req) || "V245".equals(req) || "I7".equals(req) || "V1270".equals(req) || "V202".equals(req)) {{')
s = s.replace('''            if ("V245".equals(req)) {{
                return V245.getBytes(StandardCharsets.UTF_8);
            }}
            return I7.getBytes(StandardCharsets.UTF_8);''', '''            if ("V245".equals(req)) {{
                return V245.getBytes(StandardCharsets.UTF_8);
            }}
            if ("I7".equals(req)) {{
                return I7.getBytes(StandardCharsets.UTF_8);
            }}
            return ("{\\"i\\":\\"" + req + "\\",\\"r\\":0,\\"e\\":\\"\\"}").getBytes(StandardCharsets.UTF_8);''')
open(p, 'w', encoding='utf-8', newline='\n').write(s)
print('updated helper generator for V1270/V202')
