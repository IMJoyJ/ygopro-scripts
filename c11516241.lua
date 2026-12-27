--剛鬼ザ・パワーロード・オーガ
-- 效果：
-- 战士族怪兽2只以上
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：这张卡的攻击力上升这张卡以外的自己场上的连接怪兽的连接标记合计×200。
-- ②：连接召唤的这张卡不受其他卡的效果影响。
-- ③：把自己场上1只「刚鬼」连接怪兽解放，以最多有那个连接标记数量的场上的卡为对象才能发动。那些卡破坏。
function c11516241.initial_effect(c)
	-- 连接召唤手续：使用2只以上的战士族怪兽作为连接素材。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkRace,RACE_WARRIOR),2)
	c:EnableReviveLimit()
	-- ①：这张卡的攻击力上升这张卡以外的自己场上的连接怪兽的连接标记合计×200。（注意：第14行缺少 EFFECT_FLAG_SINGLE_RANGE，导致 SetRange(LOCATION_MZONE) 不生效）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	-- 【脚本缺陷/YGO302】e1 为 EFFECT_TYPE_SINGLE 永续效果（EFFECT_UPDATE_ATTACK），设置了 SetRange(LOCATION_MZONE) 却漏设 EFFECT_FLAG_SINGLE_RANGE。按 ocgcore/effect.cpp（is_available 第64-68行）实现，未带该标志时引擎不会检查 in_range、STATUS_EFFECT_ENABLED 与 POS_FACEUP，范围限制完全失效，导致即使该卡变为里侧表示或离场，攻击力加成仍继续生效。应补上 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)。
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(c11516241.atkval)
	c:RegisterEffect(e1)
	-- ②：连接召唤的这张卡不受其他卡的效果影响。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_IMMUNE_EFFECT)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c11516241.imcon)
	e2:SetValue(c11516241.efilter)
	c:RegisterEffect(e2)
	-- ③：把自己场上1只「刚鬼」连接怪兽解放，以最多有那个连接标记数量的场上的卡为对象才能发动。那些卡破坏。（这个卡名的③的效果1回合只能使用1次）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(11516241,0))
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,11516241)
	e3:SetCost(c11516241.descost)
	e3:SetTarget(c11516241.destg)
	e3:SetOperation(c11516241.desop)
	c:RegisterEffect(e3)
end
-- 过滤条件：表侧表示的连接怪兽，用于统计①效果的攻击力加成。
function c11516241.atkfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_LINK)
end
-- ①效果的数值计算：获取自己场上这张卡以外的所有表侧表示连接怪兽的连接标记合计，乘以200作为上升的攻击力。
function c11516241.atkval(e,c)
	local tp=e:GetHandlerPlayer()
	-- 获取玩家 tp 怪兽区中除这张卡自身以外的所有表侧表示连接怪兽组成的卡片组。
	local g=Duel.GetMatchingGroup(c11516241.atkfilter,tp,LOCATION_MZONE,0,e:GetHandler())
	return g:GetSum(Card.GetLink)*200
end
-- ②效果的适用条件：仅在这张卡是以连接召唤方式出场时才生效。
function c11516241.imcon(e)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
-- ②效果的免疫过滤：免疫除了自身持有者（即这张卡自身）以外的所有效果。
function c11516241.efilter(e,te)
	return te:GetOwner()~=e:GetOwner()
end
-- ③效果的解放怪兽过滤条件：「刚鬼」（0xfc）连接怪兽，且除该怪兽本身外场上至少存在1张可被选为对象的卡。
function c11516241.rfilter(c,tp)
	-- 检查卡片 c 是否属于「刚鬼」字段的连接怪兽，并确认在将其解放后场上仍至少有1张可作为对象的卡。
	return c:IsSetCard(0xfc) and c:IsType(TYPE_LINK) and Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,c)
end
-- ③效果的发动代价：选择并解放自己场上1只满足条件的「刚鬼」连接怪兽，同时记录其连接标记数量。
function c11516241.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认自己场上存在至少1只可解放且满足 c11516241.rfilter 条件的怪兽。
	if chk==0 then return Duel.CheckReleaseGroup(tp,c11516241.rfilter,1,nil,tp) end
	-- 向玩家 tp 发出“请选择要解放的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	-- 让玩家 tp 从自己场上选择1只满足条件的「刚鬼」连接怪兽作为解放代价。
	local g=Duel.SelectReleaseGroup(tp,c11516241.rfilter,1,1,nil,tp)
	e:SetLabel(g:GetFirst():GetLink())
	-- 将选中的「刚鬼」连接怪兽以代价原因解放。
	Duel.Release(g,REASON_COST)
end
-- ③效果的对象选择与信息设置：以场上最多有被解放怪兽连接标记数量的卡为对象，并登记破坏操作信息。
function c11516241.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	if chk==0 then return true end
	local ct=e:GetLabel()
	-- 让玩家 tp 从双方场上选择 1 到 ct（被解放怪兽的连接标记数）张卡作为破坏对象。
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,ct,nil)
	-- 设置当前连锁的破坏操作信息，对象为选中的卡片组 g，数量为 g 的张数。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- ③效果的处理：筛选出仍与本效果相关联的对象卡并全部破坏。
function c11516241.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的所有对象卡，并过滤出仍与本效果 e 保持关联的卡。
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if tg:GetCount()>0 then
		-- 将这些仍相关联的对象卡以效果原因破坏。
		Duel.Destroy(tg,REASON_EFFECT)
	end
end
