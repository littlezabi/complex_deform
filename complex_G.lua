local currency = 'Gold'
local playerEarnings = 210
local playerInventory = {}
local playerPurchasedItems = 0
local spents = 0
local discount = 0
local discount_map = {
  20,
  30,
  40,
  50
}



local shopItems = {
  {
    i = 1,
    n = "Health Potion",
    p = 30,
    a = 50,
    s = 'HP'
  },

  {
    i = 2,
    n = "Mana Potion",
    p = 40,
    a = 30,
    s = 'MP'
  },

  {
    i = 3,
    n = "Iron Sword",
    p = 100,
    a = 15,
    s = 'ATK',
  },

  {
    i = 4,
    n = "Steel Shield",
    p = 120,
    a = 10,
    s = 'DEF',
  },

  {
    i = 5,
    n = "Magic Ring",
    p = 150,
    a = 20,
    s = 'MAG',
  }
}

local input_keys = {
  '1 - Inventory',
  '2 - Shop',
  '3 - Stats',
  '4 - Sell back inventory items'
}

function ShopMenu()
  for i = 1, #shopItems do
    print('#'.. shopItems[i].i .. ' - ' .. ' name: ' .. shopItems[i].n .. ' price: ' .. shopItems[i].p .. ' ' .. currency .. ' +' .. shopItems[i].a .. ' ' .. shopItems[i].s)
  end
end

function DisplayItem(item)
  print('#'.. item.i .. ' - ' .. item.n .. ' price: ' .. item.p .. ' ' .. currency .. ' +' .. item.a .. ' ' .. item.s)
end

function RemoveFromInventory(item)
  table.remove(playerInventory, item.i)
end

function SellBack()
  print('select id to sell back item or 0 to quite')
  while true do
    ShowPlayerInventory(false)
    local input = TakeInput()
    if input == 0 then
      break
    end
    local item = GetPlayerInventoryItem(input)
    if item ~= false then
      DisplayItem(item)
      print('Sell back on 50% -- ' .. ' Cofirm 1 ' .. ' 0 Cancel')
      local confirm = TakeInput()
      if confirm == 1 then
        RemoveFromInventory(item)
        playerEarnings = playerEarnings + (item.p / 2)
        print("Item removed from inventory")

      end

    else
      print("item not found...")
    end

  end

end


function ShowPlayerInventory(title)
  if title then
    print("╔═════════════════════════╗")
    print("║    🏪 Your Inventory    ║")
    print("╚═════════════════════════╝")
  end

  for i = 1, #playerInventory do
    local item = shopItems[playerInventory[i]]
    DisplayItem(item)
    -- print('#'.. item.i .. ' - ' .. ' name: ' .. item.n .. ' price: ' .. item.p .. ' ' .. currency .. ' +' .. item.a .. ' ' .. item.s)
  end
end

function TakeInput()
  local i = tonumber(io.read())
  return i
end

function ShowPlayerStats()
  print("Golds: " .. playerEarnings .. ' Spents: ' .. spents .. ' ' .. currency)
end

function ShowOptions()
  for i = 1, #input_keys do
    print(input_keys[i])
  end
end


function GetPlayerInventoryItem(id)
  local item = shopItems[playerInventory[id]]
  if item ~= nil then
    return item
  end
  return false
end

function ApplyDiscount(price)
  return price * (discount / 100)
end


function CurrentDiscount(purchased_items)
  if purchased_items == 1 then
    discount = discount_map[1]
  elseif purchased_items == 2 then
    discount = discount_map[2]
  elseif purchased_items == 3 then
    discount = discount_map[3]
  elseif purchased_items >= 4 then
    discount = discount_map[4]
  end
  return discount
end

function PurchaseSummary(bought_items)
  print('[ SUMMARY ]')
  print('Items bought: ' .. #bought_items)
  for i = 1, #bought_items do
    local _id = bought_items[i]
    print('- ' .. shopItems[_id].n)
  end
end

function PurchaseItems()
  local input = nil

  ShopMenu()

  local bought_items = {}
  while input ~= 0 do

    print("Enter item id to purchase or 0 to quite")

    input = TakeInput()
    if input == 0 then
      break
    end
    if input == nil then
      print("Only numbers is allowed.")
    end
    local found = false
    for i = 1, #shopItems do
      if input == shopItems[i].i then
        local item = shopItems[i]

        if GetPlayerInventoryItem(i) ~= false then
          print("You already have this item.")
          break
        end

        if item.p > playerEarnings then
          print("Not enough golds to purchase this item.")
          break
        end

        if CurrentDiscount(playerPurchasedItems) > 0  then
          print("Hurrrr you got %" .. discount .. ' discount.')
        end

        table.insert(playerInventory, item.i)
        playerEarnings = playerEarnings - ApplyDiscount(item.p)
        spents = spents + ApplyDiscount(item.p)
        found = true
        playerPurchasedItems = playerPurchasedItems + 1
        table.insert(bought_items, item.i)
        print("Item was added to your inventory.")
        print("Remaining golds " .. playerEarnings .. ' golds')

        break
      end
    end
    if not found then
      print('item with id ' .. input .. ' is not available.')
    end
  end
  PurchaseSummary(bought_items)
end

while true do

  ShowOptions()
  local user_input = TakeInput()
  if user_input == 1 then
    ShowPlayerInventory(true)


  elseif user_input == 2 then
    PurchaseItems()

  elseif user_input == 3 then
    ShowPlayerStats()

  elseif user_input == 4 then
    SellBack()
  end


end


