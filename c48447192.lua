--剣の煌き
-- 效果：
-- 名字带有「X-剑士」的怪兽才能装备。装备怪兽战斗破坏对方怪兽的场合，可以把对方场上存在的1张卡破坏。此外，可以把自己场上存在的1只怪兽解放，自己墓地存在的这张卡回到卡组最上面。
function c48447192.initial_effect(c)
	-- 作为装备魔法卡发动：以场上1只名字带有「X-剑士」的表侧表示怪兽为对象并把这张卡装备
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c48447192.target)
	e1:SetOperation(c48447192.operation)
	c:RegisterEffect(e1)
	-- 装备怪兽战斗破坏对方怪兽的场合，可以把对方场上存在的1张卡破坏。（注：descon未校验被破坏怪兽是否为对方怪兽，详见第62行诊断）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetDescription(aux.Stringid(48447192,0))  --"对方场上存在的1张卡破坏"
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_BATTLE_DESTROYING)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(c48447192.descon)
	e2:SetTarget(c48447192.destg)
	e2:SetOperation(c48447192.desop)
	c:RegisterEffect(e2)
	-- 名字带有「X-剑士」的怪兽才能装备。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_EQUIP_LIMIT)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetValue(c48447192.eqlimit)
	c:RegisterEffect(e3)
	-- 此外，可以把自己场上存在的1只怪兽解放，自己墓地存在的这张卡回到卡组最上面。
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_TODECK)
	e4:SetDescription(aux.Stringid(48447192,1))  --"回到卡组最上面"
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCost(c48447192.retcost)
	e4:SetTarget(c48447192.rettg)
	e4:SetOperation(c48447192.retop)
	c:RegisterEffect(e4)
end
-- 装备限制判定函数：仅允许名字带有「X-剑士」（0x100d）的怪兽装备此卡
function c48447192.eqlimit(e,c)
	return c:IsSetCard(0x100d)
end
-- 装备对象过滤器：筛选表侧表示且名字带有「X-剑士」（0x100d）的怪兽
function c48447192.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x100d)
end
-- 发动时的对象处理函数：校验chkc合法性、确认双方场上存在表侧表示的「X-剑士」怪兽并选择1只作为装备对象
function c48447192.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c48447192.filter(chkc) end
	-- 检查双方怪兽区是否存在至少1只表侧表示的「X-剑士」怪兽
	if chk==0 then return Duel.IsExistingTarget(c48447192.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 提示玩家选择要装备的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从双方怪兽区选择1只表侧表示的「X-剑士」怪兽作为装备对象
	Duel.SelectTarget(tp,c48447192.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：将这张卡自身作为装备卡进行装备
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 发动时的效果处理函数：确认这张卡与对象怪兽均仍与效果关联且对象表侧表示后执行装备
function c48447192.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的装备对象怪兽
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将这张卡作为玩家tp的装备卡装备给对象怪兽tc
		Duel.Equip(tp,c,tc)
	end
end
-- ②效果的发动条件函数：获取装备怪兽并判断是否在EVENT_BATTLE_DESTROYING事件组eg中（存在缺陷，见第62行）
function c48447192.descon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	-- 【真实缺陷 / YGO398】卡文写明「装备怪兽战斗破坏对方怪兽的场合」，且 `eqlimit` 仅限制「X-剑士」（允许装备给对方怪兽）。但此处仅判断 `ec and eg:IsContains(ec)`，未校验被战斗破坏怪兽的控制者（如 `ec:GetBattleTarget():IsPreviousControler(1-tp)` 或 `ec:IsControler(tp)`）。实际影响：若将此卡装备给对方场上的「X-剑士」怪兽，或己方装备怪兽被转移控制权后战斗破坏己方（tp）怪兽，均会误触发「破坏对方场上1张卡」。正确思路：增加被破坏怪兽原控制者为对方的校验（例如 `local bc=ec:GetBattleTarget()` 后确认 `bc:IsPreviousControler(1-tp)` 且依规则确认装备怪兽归属）
	return ec and eg:IsContains(ec)
end
-- ②效果的对象处理函数：校验chkc合法性、确认对方场上存在卡并选择1张作为破坏对象
function c48447192.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) end
	-- 检查对方场上是否存在至少1张卡
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 提示玩家选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从对方场上选择1张卡作为破坏对象
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置操作信息：以效果破坏对象卡g
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- ②效果的效果处理函数：确认对象仍与效果关联后将其以效果破坏
function c48447192.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的破坏对象卡
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 以效果破坏对象卡tc
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
-- ③效果的发动代价函数：检查并解放自己场上1只怪兽作为发动cost
function c48447192.retcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在至少1只可解放的怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,aux.TRUE,1,nil) end
	-- 让玩家选择自己场上1只可解放的怪兽
	local g=Duel.SelectReleaseGroup(tp,aux.TRUE,1,1,nil)
	-- 将所选怪兽以cost原因解放
	Duel.Release(g,REASON_COST)
end
-- ③效果的目标检查函数：检查这张卡自身是否可以回到卡组并设置操作信息
function c48447192.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToDeck() end
	-- 设置操作信息：将这张卡自身送回卡组
	Duel.SetOperationInfo(0,CATEGORY_TODECK,e:GetHandler(),1,0,0)
end
-- ③效果的效果处理函数：确认这张卡仍在墓地且与效果关联后将其放到卡组最上面
function c48447192.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡自身以效果放到持有者卡组的最上面（SEQ_DECKTOP）
		Duel.SendtoDeck(c,nil,SEQ_DECKTOP,REASON_EFFECT)
	end
end
