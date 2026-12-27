--ゴゴゴゴーレム－GF
-- 效果：
-- 这张卡不能通常召唤。把自己场上1只名字带有「隆隆隆」的怪兽解放的场合才能特殊召唤。这张卡的攻击力变成解放的那只怪兽的原本攻击力2倍的数值。这张卡的战斗发生的对对方的战斗伤害变成一半。此外，1回合1次，对方场上有效果怪兽的效果发动时发动。这张卡的攻击力下降1500，那个效果无效。
function c2948263.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e1)
	-- 把自己场上1只名字带有「隆隆隆」的怪兽解放的场合才能特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetRange(LOCATION_HAND)
	e2:SetCondition(c2948263.spcon)
	e2:SetTarget(c2948263.sptg)
	e2:SetOperation(c2948263.spop)
	c:RegisterEffect(e2)
	-- 这张卡的战斗发生的对对方的战斗伤害变成一半。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_CHANGE_INVOLVING_BATTLE_DAMAGE)
	-- 通过 aux.ChangeBattleDamage(1,HALF_DAMAGE) 将这张卡战斗发生的对对方(1)的战斗伤害改为一半。
	e3:SetValue(aux.ChangeBattleDamage(1,HALF_DAMAGE))
	c:RegisterEffect(e3)
	-- 此外，1回合1次，对方场上有效果怪兽的效果发动时发动。这张卡的攻击力下降1500，那个效果无效。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(2948263,0))  --"效果无效"
	e4:SetCategory(CATEGORY_DISABLE)
	e4:SetType(EFFECT_TYPE_QUICK_F)
	e4:SetCode(EVENT_CHAINING)
	e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetCondition(c2948263.discon)
	e4:SetTarget(c2948263.distg)
	e4:SetOperation(c2948263.disop)
	c:RegisterEffect(e4)
end
-- 特殊召唤解放素材过滤函数：检查该卡是否属于「隆隆隆」(0x59)字段，且解放后怪兽区仍有空位并满足自己控制或对方表侧表示的条件。
function c2948263.spfilter(c,tp)
	return c:IsSetCard(0x59)
		-- 确认解放该卡后自己怪兽区仍有至少 1 个可用空位，且该卡是自己控制的卡（含里侧）或对方场上的表侧表示卡（如受可解放对方怪兽效果影响时）。
		and Duel.GetMZoneCount(tp,c)>0 and (c:IsControler(tp) or c:IsFaceup())
end
-- 特殊召唤手续条件检查函数：确认场上存在至少 1 只符合 spfilter 条件的可解放「隆隆隆」怪兽。
function c2948263.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查玩家 tp 的场上是否存在至少 1 只符合 spfilter 条件、可因特殊召唤原因解放的「隆隆隆」怪兽。
	return Duel.CheckReleaseGroupEx(tp,c2948263.spfilter,1,REASON_SPSUMMON,false,nil,tp)
end
-- 特殊召唤手续目标选择函数：筛选符合 spfilter 的可解放「隆隆隆」怪兽并让玩家选择 1 只暂存。
function c2948263.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取玩家 tp 场上可因特殊召唤原因解放的卡片组（不含手卡），并按 spfilter 筛选出符合条件的「隆隆隆」怪兽。
	local g=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(c2948263.spfilter,nil,tp)
	-- 向玩家 tp 发送选择提示：请选择要解放的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 特殊召唤手续执行函数：解放选中的「隆隆隆」怪兽，并将本卡攻击力设为该怪兽原本攻击力的 2 倍。
function c2948263.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local tc=e:GetLabelObject()
	-- 以特殊召唤原因(REASON_SPSUMMON)将选中的「隆隆隆」怪兽解放。
	Duel.Release(tc,REASON_SPSUMMON)
	local atk=tc:GetBaseAttack()
	-- 这张卡的攻击力变成解放的那只怪兽的原本攻击力2倍的数值。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SET_ATTACK)
	e1:SetValue(atk*2)
	e1:SetReset(RESET_EVENT+0xff0000)
	c:RegisterEffect(e1)
end
-- 无效效果触发条件：本卡未被战斗破坏、该连锁可被效果无效，且是对方在怪兽区域发动的怪兽效果。
function c2948263.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁 ev 的发动控制者(tgp)和发动位置(loc)。
	local tgp,loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_CONTROLER,CHAININFO_TRIGGERING_LOCATION)
	-- 检查本卡未处于战斗破坏确定状态，且连锁 ev 的效果可以被无效。
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and Duel.IsChainDisablable(ev)
		and tgp~=tp and re:IsActiveType(TYPE_MONSTER) and loc==LOCATION_MZONE
end
-- 无效效果目标函数：必发效果直接返回 true，并设置使对象连锁怪兽效果无效的操作信息。
function c2948263.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：预计使连锁对象 eg 的效果无效(CATEGORY_DISABLE)。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- 无效效果处理函数：处理时检查表侧、攻击力>=1500、关联性、直接连锁及未战破，随后无效对象效果并下降自身攻击力。存在真实缺陷(YGO310)：未检查 Duel.NegateEffect(ev) 返回值即无条件下降 1500 攻击力，与「下降攻击力和无效同时进行」的官方裁定不符，应仅在无效成功时下降攻击力。
function c2948263.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时再校验：若本卡已里侧表示、攻击力不足 1500、不再与效果关联、未直接连锁于 ev 之后，或已确定战斗破坏，则什么都不做直接返回。
	if c:IsFacedown() or c:GetAttack()<1500 or not c:IsRelateToEffect(e) or Duel.GetCurrentChain()~=ev+1 or c:IsStatus(STATUS_BATTLE_DESTROYED) then
		return
	end
	-- 使连锁 ev 的效果无效。真实缺陷(YGO310)：丢弃了 Duel.NegateEffect(ev) 的 boolean 返回值，导致若目标效果实际无法被无效（返回 false）时后续代码仍会错误地执行自身攻击力下降 1500；实战中会无端亏损攻击力，正确写法应判断 if Duel.NegateEffect(ev) then 再注册降攻效果。
	Duel.NegateEffect(ev)
	-- 这张卡的攻击力下降1500
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(-1500)
	c:RegisterEffect(e1)
end
