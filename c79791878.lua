--光の黄金櫃
-- 效果：
-- 这个卡名的②③的效果1回合各能使用1次。
-- ①：这张卡只要在魔法与陷阱区域存在，不会被怪兽的效果破坏。
-- ②：自己主要阶段才能发动。除「光之黄金柜」外的有「光之黄金柜」的卡名记述的1张卡从卡组加入手卡。
-- ③：对方从墓地把怪兽特殊召唤的场合，从手卡丢弃1张魔法卡，以那之内的1只为对象才能发动。那只怪兽送去墓地。
local s,id,o=GetID()
-- 初始化「光之黄金柜」：登记卡名记述代码，注册发动空效果e1、怪兽效破抗性e2、检索起动效果e3、墓地特召触发送墓效果e4及合并延迟事件监听。
function s.initial_effect(c)
	-- 登记本卡文本记述了「光之黄金柜」（79791878）的卡名。
	aux.AddCodeList(c,79791878)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：这张卡只要在魔法与陷阱区域存在，不会被怪兽的效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetValue(s.indesval)
	c:RegisterEffect(e2)
	-- 这个卡名的②③的效果1回合各能使用1次。②：自己主要阶段才能发动。除「光之黄金柜」外的1张有「光之黄金柜」的卡名记述的卡从卡组加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))  --"检索"
	e3:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,id)
	e3:SetTarget(s.srtg)
	e3:SetOperation(s.srop)
	c:RegisterEffect(e3)
	-- 这个卡名的②③的效果1回合各能使用1次。③：对方从墓地把怪兽特殊召唤的场合，从手卡丢弃1张魔法卡，以那之内的1只为对象才能发动。那只怪兽送去墓地。【脚本缺陷】e4 漏写了 SetCategory(CATEGORY_TOGRAVE)。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))  --"送去墓地"
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e4:SetCode(EVENT_CUSTOM+id)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCountLimit(1,id+o)
	e4:SetCondition(s.gycon)
	e4:SetCost(s.gycost)
	e4:SetTarget(s.gytg)
	e4:SetOperation(s.gyop)
	c:RegisterEffect(e4)
	-- 为本卡注册基于特殊召唤成功事件的合并延迟自定义事件（EVENT_CUSTOM+id），避免同一连锁内多次特召导致③效果重复触发。
	aux.RegisterMergedDelayedEvent(c,id,EVENT_SPSUMMON_SUCCESS)
end
-- 效破抗性判定函数：仅当破坏来源为怪兽效果时返回true。
function s.indesval(e,re)
	return re:IsActiveType(TYPE_MONSTER)
end
-- 检索筛选函数：判断卡片是否记述了「光之黄金柜」卡名、可加入手卡且不是「光之黄金柜」自身。
function s.srfilter(c)
	-- 检查卡片文本是否记载卡号id、能否加入手卡且卡名不为id。
	return aux.IsCodeListed(c,id) and c:IsAbleToHand() and not c:IsCode(id)
end
-- ②效果的发动检测与信息登记：确认卡组有满足srfilter的卡并登记从卡组加入手卡的CATEGORY_TOHAND操作信息。
function s.srtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 校验自己卡组是否存在至少1张符合检索条件的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.srfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记从自己卡组将1张卡加入手卡（CATEGORY_TOHAND）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果结算：从自己卡组选择1张满足条件的卡加入手卡并给对方确认。
function s.srop(e,tp,eg,ep,ev,re,r,rp)
	-- 向控制者发送“请选择要加入手牌的卡”的提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让控制者从自己卡组选择1张满足srfilter条件的卡。
	local g=Duel.SelectMatchingCard(tp,s.srfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果原因将选中的卡加入控制者手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示刚刚检索加入手卡的卡。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 筛选函数：判断卡片是否由对方从墓地特殊召唤、可被送去墓地且原本种类为怪兽。
function s.gyfilter(c,tp)
	return c:IsSummonLocation(LOCATION_GRAVE) and c:IsSummonPlayer(1-tp) and c:IsAbleToGrave() and bit.band(c:GetOriginalType(),TYPE_MONSTER)~=0
end
-- ③效果发动条件：检查事件卡片组eg中是否存在至少1张满足gyfilter条件的怪兽。
function s.gycon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.gyfilter,1,nil,tp)
end
-- 代价筛选函数：判断卡片是否为可丢弃的魔法卡。
function s.disfilter(c)
	return c:IsType(TYPE_SPELL) and c:IsDiscardable()
end
-- ③效果代价：确认手卡存在可丢弃的魔法卡并在发动时丢弃1张。
function s.gycost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 校验自己手卡是否存在至少1张满足disfilter条件的魔法卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.disfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 以代价和丢弃原因让控制者从手卡选择并丢弃1张魔法卡。
	Duel.DiscardHand(tp,s.disfilter,1,1,REASON_COST+REASON_DISCARD)
end
-- ③效果对象选择与信息登记：筛选eg中符合条件的怪兽作为可选对象（仅1只时自动设为对象，多只时手动选择1只），并登记CATEGORY_TOGRAVE操作信息。
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local g=eg:Filter(s.gyfilter,nil,tp)
	-- 对象转移校验：确认chkc位于怪兽区且属于满足gyfilter条件的卡片组g。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and aux.IsInGroup(chkc,g) end
	-- 校验场上怪兽区是否存在至少1张属于g且可成为对象的怪兽。
	if chk==0 then return Duel.IsExistingTarget(aux.IsInGroup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,g) end
	local sg
	if g:GetCount()==1 then
		sg=g:Clone()
		-- 当符合条件的怪兽只有1只时，直接将该怪兽设为本次效果的对象。
		Duel.SetTargetCard(sg)
	else
		-- 向控制者发送“请选择要送去墓地的卡”的提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		-- 当符合条件的怪兽有多只时，让控制者从其中选择1只作为效果对象。
		sg=Duel.SelectTarget(tp,aux.IsInGroup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,g)
	end
	-- 登记将对象怪兽1只送去墓地（CATEGORY_TOGRAVE）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,sg,1,0,0)
end
-- ③效果结算：获取对象怪兽，若其仍与效果有联系则以效果原因送去墓地。
function s.gyop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因将对象怪兽送去墓地。【脚本缺陷 YGO402】效果 e4 的初始化漏写了 e4:SetCategory(CATEGORY_TOGRAVE)，尽管 gytg 已调用 SetOperationInfo 登记 CATEGORY_TOGRAVE，缺少 SetCategory 仍会导致依赖 Effect:IsHasCategory 判定的场景漏判，应在 initial_effect 中补充 e4:SetCategory(CATEGORY_TOGRAVE)。
		Duel.SendtoGrave(tc,REASON_EFFECT)
	end
end
