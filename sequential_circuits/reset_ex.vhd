-- Reset automático via expressão booleana explícita
reset_auto <=
    (not A and not B and q2 and not q1 and not q0) or
    (not A and B     and q2 and not q1 and q0)     or
    (A     and not B and q2 and q1     and not q0) or
    (A     and B     and q2 and q1     and q0);
