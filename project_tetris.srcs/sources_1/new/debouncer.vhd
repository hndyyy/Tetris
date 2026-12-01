library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity debouncer is
    Generic (
        COUNT_MAX   : integer := 255;
        COUNT_WIDTH : integer := 8
    );
    Port (
        clk : in  STD_LOGIC;
        I   : in  STD_LOGIC;
        O   : out STD_LOGIC
    );
end debouncer;

architecture Behavioral of debouncer is
    signal count  : unsigned(COUNT_WIDTH - 1 downto 0) := (others => '0');
    signal Iv     : STD_LOGIC := '0';
    signal O_reg  : STD_LOGIC := '0';
    signal sync_0 : STD_LOGIC := '0';
    signal sync_1 : STD_LOGIC := '0';
begin
    O <= O_reg;

    process(clk)
    begin
        if rising_edge(clk) then
            -- 2-stage synchronizer for asynchronous push button input
            sync_0 <= I;
            sync_1 <= sync_0;

            if sync_1 = Iv then
                if count = to_unsigned(COUNT_MAX, COUNT_WIDTH) then
                    O_reg <= sync_1;
                else
                    count <= count + 1;
                end if;
            else
                count <= (others => '0');
                Iv    <= sync_1;
            end if;
        end if;
    end process;
end Behavioral;
