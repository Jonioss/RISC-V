library ieee;
use ieee.std_logic_1164.all;

entity barrelshifter is
    -- FOR SLL / SRL / SRA INSTRUCTIONS --
    port(a: in std_logic_vector(31 downto 0);
        b: in std_logic_vector(4 downto 0);
        c: in std_logic_vector(1 downto 0);
        outp: out std_logic_vector(31 downto 0));
end entity barrelshifter;

architecture rtl of barrelshifter is
    
    -- THE STAGES OF THE BARRELSHIFTER --
    signal a_lr, a_stage1, a_stage2, a_stage3, a_stage4, a_stage5: std_logic_vector(31 downto 0);

    -- THE BIT TO FILL FOR ARITHMETIC SHIFT --
    signal fill: std_logic;
    
    -- FUNCTION TO SHIFT A BY N BITS TO THE RIGHT (LOGICALLY) --
    function SHIFT(
        a: in std_logic_vector(31 downto 0);
        n: in natural;
        fill: in std_logic
    ) return std_logic_vector is
        variable a_shifted: std_logic_vector(31 downto 0);
    begin
        a_shifted := (n-1 downto 0 => fill) & a(31 downto n);
        return a_shifted;
    end function SHIFT;

    -- FUNCTION TO REVERSE THE ORDER OF THE BITS OF A --
    function SWAP(
        a: in std_logic_vector(31 downto 0)
    ) return std_logic_vector is
        variable a_swapped: std_logic_vector(31 downto 0);
    begin
        for i in 0 to 31 loop
            a_swapped(i) := a(31-i);
        end loop;
        return a_swapped;
    end function SWAP;

begin
    -- FILL BIT --
    fill <= a(31) and c(1);

    -- MUX_LR0 --
    a_lr <= a when c(0)='1' else SWAP(a);

    -- MUX1 --
    a_stage1 <= a_lr when b(4)='0' else SHIFT(a_lr, 16, fill);

    -- MUX2 --
    a_stage2 <= a_stage1 when b(3)='0' else SHIFT(a_stage1, 8, fill);

    -- MUX3 --
    a_stage3 <= a_stage2 when b(2)='0' else SHIFT(a_stage2, 4, fill);

    -- MUX4 --
    a_stage4 <= a_stage3 when b(1)='0' else SHIFT(a_stage3, 2, fill);

    -- MUX5 --
    a_stage5 <= a_stage4 when b(0)='0' else SHIFT(a_stage4, 1, fill);

    -- MUX_LR1 --
    outp <= a_stage5 when c(0)='1' else SWAP(a_stage5);
end architecture rtl;

