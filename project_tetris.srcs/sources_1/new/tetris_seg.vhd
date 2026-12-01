library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tetris_seg is
    Port (
        clk : in  STD_LOGIC;
        num : in  STD_LOGIC_VECTOR(12 downto 0);
        seg : out STD_LOGIC_VECTOR(7 downto 0);
        an  : out STD_LOGIC_VECTOR(3 downto 0)
    );
end tetris_seg;

architecture Behavioral of tetris_seg is
    constant DIV_MAX : unsigned(12 downto 0) := (others => '1');

    signal divider : unsigned(12 downto 0) := (others => '0');
    signal bcd     : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
    signal dec_bcd : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
    signal an_reg  : STD_LOGIC_VECTOR(3 downto 0) := "1110";
begin

    an <= an_reg;

    -- Synchronous clock divider & 4-digit BCD multiplexing
    process(clk)
        variable num_int : integer range 0 to 8191;
    begin
        if rising_edge(clk) then
            divider <= divider + 1;

            if divider = DIV_MAX then
                num_int := to_integer(unsigned(num));
                bcd(3 downto 0)   <= std_logic_vector(to_unsigned(num_int mod 10, 4));
                bcd(7 downto 4)   <= std_logic_vector(to_unsigned((num_int / 10) mod 10, 4));
                bcd(11 downto 8)  <= std_logic_vector(to_unsigned((num_int / 100) mod 10, 4));
                bcd(15 downto 12) <= std_logic_vector(to_unsigned((num_int / 1000) mod 10, 4));

                case an_reg is
                    when "1110" =>
                        an_reg  <= "1101";
                        dec_bcd <= bcd(7 downto 4);
                    when "1101" =>
                        an_reg  <= "1011";
                        dec_bcd <= bcd(11 downto 8);
                    when "1011" =>
                        an_reg  <= "0111";
                        dec_bcd <= bcd(15 downto 12);
                    when others =>
                        an_reg  <= "1110";
                        dec_bcd <= bcd(3 downto 0);
                end case;
            end if;
        end if;
    end process;

    -- BCD to active-low 7-segment decoder (bit 7 = decimal point off)
    process(dec_bcd)
    begin
        case dec_bcd is
            when "0000" => seg <= "11000000"; -- 0
            when "0001" => seg <= "11111001"; -- 1
            when "0010" => seg <= "10100100"; -- 2
            when "0011" => seg <= "10110000"; -- 3
            when "0100" => seg <= "10011001"; -- 4
            when "0101" => seg <= "10010010"; -- 5
            when "0110" => seg <= "10000010"; -- 6
            when "0111" => seg <= "11111000"; -- 7
            when "1000" => seg <= "10000000"; -- 8
            when "1001" => seg <= "10010000"; -- 9
            when others => seg <= "11111111"; -- blank
        end case;
    end process;

end Behavioral;
