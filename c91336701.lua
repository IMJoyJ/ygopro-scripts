--魔導耀士 デイブレイカー
-- 效果：
-- 魔法师族怪兽2只
-- 这个卡名的②④的效果1回合各能使用1次。
-- ①：这张卡连接召唤的场合发动。给这张卡放置1个魔力指示物。
-- ②：这张卡所连接区有魔法师族怪兽特殊召唤的场合发动。给这张卡放置1个魔力指示物。
-- ③：这张卡的攻击力上升这张卡的魔力指示物数量×300。
-- ④：把这张卡2个魔力指示物取除，以场上1张卡为对象才能发动。那张卡破坏。
function c91336701.initial_effect(c)
	c:EnableCounterPermit(0x1)
	c:EnableReviveLimit()
	-- 定义连接召唤素材手续：恰好需要2只魔法师族怪兽作为连接素材。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkRace,RACE_SPELLCASTER),2,2)
	-- ①：这张卡连接召唤的场合发动。给这张卡放置1个魔力指示物。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(91336701,0))
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c91336701.ctcon1)
	e1:SetTarget(c91336701.cttg)
	e1:SetOperation(c91336701.ctop)
	c:RegisterEffect(e1)
	-- ②：这张卡所连接区有魔法师族怪兽特殊召唤的场合发动。给这张卡放置1个魔力指示物。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(91336701,1))
	e2:SetCategory(CATEGORY_COUNTER)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,91336701)
	e2:SetCondition(c91336701.ctcon2)
	e2:SetTarget(c91336701.cttg)
	e2:SetOperation(c91336701.ctop)
	c:RegisterEffect(e2)
	-- ③：这张卡的攻击力上升这张卡的魔力指示物数量×300。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetValue(c91336701.atkval)
	c:RegisterEffect(e3)
	-- ④：把这张卡2个魔力指示物取除，以场上1张卡为对象才能发动。那张卡破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(91336701,2))
	e4:SetCategory(CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,91336702)
	e4:SetCost(c91336701.descost)
	e4:SetTarget(c91336701.destg)
	e4:SetOperation(c91336701.desop)
	c:RegisterEffect(e4)
end
c91336701.mentioned_counter={
	[0x1]=true,
}
-- ①效果发动条件ctcon1：检查这张卡是否是通过连接召唤登场的。
function c91336701.ctcon1(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
-- ①②共用目标函数cttg：因均为必发诱发效果，chk==0直接返回true，并登记放置1个魔力指示物（0x1）的操作信息。
function c91336701.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：预计放置1个魔力指示物（0x1）。
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0x1)
end
-- ①②共用效果处理ctop：若这张卡仍与本效果关联，则给这张卡放置1个魔力指示物（0x1）。
function c91336701.ctop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		e:GetHandler():AddCounter(0x1,1)
	end
end
-- ②效果辅助筛选cfilter：检查怪兽是否处于表侧表示、属于指定卡片组g（连接区卡片）且种族为魔法师族。
function c91336701.cfilter(c,g)
	return c:IsFaceup() and g:IsContains(c) and c:IsRace(RACE_SPELLCASTER)
end
-- ②效果发动条件ctcon2：获取本卡当前连接区的卡片组lg，检查事件组eg中是否存在满足cfilter的魔法师族怪兽。
function c91336701.ctcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实缺陷/YGO396】仅通过GetLinkedGroup()获取当前仍在连接区的怪兽并配合c:IsFaceup()检查eg，未配合GetLinkedZone()+GetPreviousSequence()处理特殊召唤后在同一处理内立刻离场或盖放的怪兽。在彼岸自爆等召唤后马上离场的场景下，该怪兽已不在lg中或非表侧，会导致必发效果②漏触发。正确做法应记录连接区bitmask并对离场怪兽补判其先前位置、先前控制者及先前信息。
	local lg=e:GetHandler():GetLinkedGroup()
	return lg and eg:IsExists(c91336701.cfilter,1,nil,lg)
end
-- ③效果数值函数atkval：返回这张卡上魔力指示物（0x1）数量乘以300的攻击力增益。
function c91336701.atkval(e,c)
	return c:GetCounter(0x1)*300
end
-- ④效果代价descost：检查并从这张卡上取除2个魔力指示物（0x1）作为发动代价（REASON_COST）。
function c91336701.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanRemoveCounter(tp,0x1,2,REASON_COST) end
	e:GetHandler():RemoveCounter(tp,0x1,2,REASON_COST)
end
-- ④效果目标函数destg：检查并选择场上1张卡作为破坏对象，并登记破坏操作信息。
function c91336701.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	-- 在合法性检查阶段（chk==0），确认场上存在至少1张可作为对象的卡。
	if chk==0 then return Duel.IsExistingTarget(nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向玩家发送选择提示：“请选择要破坏的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从双方场上选择1张卡作为本效果的对象。
	local g=Duel.SelectTarget(tp,nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 设置操作信息：预计破坏所选的1张对象卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ④效果处理desop：获取第一个目标卡，若其仍与本效果关联则以效果破坏之。
function c91336701.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的第一个对象卡tc。
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 将目标卡tc以效果原因（REASON_EFFECT）破坏。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
