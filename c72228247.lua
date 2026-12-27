--マギアス・パラディオン
-- 效果：
-- 「魔导之圣像骑士」以外的「圣像骑士」怪兽1只
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：这张卡的攻击力上升这张卡所连接区的怪兽的原本攻击力数值。
-- ②：这张卡所连接区的怪兽不能攻击。
-- ③：这张卡所连接区有效果怪兽特殊召唤的场合才能发动。从卡组把1只「圣像骑士」怪兽加入手卡。
function c72228247.initial_effect(c)
	-- 「魔导之圣像骑士」以外的「圣像骑士」怪兽1只
	aux.AddLinkProcedure(c,c72228247.matfilter,1,1)
	c:EnableReviveLimit()
	-- ①：这张卡的攻击力上升这张卡所连接区的怪兽的原本攻击力数值。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(c72228247.atkval)
	c:RegisterEffect(e1)
	-- ②：这张卡所连接区的怪兽不能攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetTarget(c72228247.antg)
	c:RegisterEffect(e2)
	-- ③：这张卡所连接区有效果怪兽特殊召唤的场合才能发动。从卡组把1只「圣像骑士」怪兽加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(72228247,0))
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetCountLimit(1,72228247)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c72228247.thcon)
	e3:SetTarget(c72228247.thtg)
	e3:SetOperation(c72228247.thop)
	c:RegisterEffect(e3)
end
-- 连接素材过滤函数：必须为「圣像骑士」卡且连接卡名不为「魔导之圣像骑士」。
function c72228247.matfilter(c)
	return c:IsLinkSetCard(0x116) and not c:IsLinkCode(72228247)
end
-- 计算攻击力上升数值的函数：筛选这张卡所连接区内的表侧表示怪兽，返回它们的原本攻击力总和。
function c72228247.atkval(e,c)
	local g=e:GetHandler():GetLinkedGroup():Filter(Card.IsFaceup,nil)
	return g:GetSum(Card.GetBaseAttack)
end
-- 攻击限制的目标过滤函数：判断怪兽是否位于这张卡所连接区内。
function c72228247.antg(e,c)
	return e:GetHandler():GetLinkedGroup():IsContains(c)
end
-- 诱发条件过滤函数：判断特殊召唤的怪兽是否为效果怪兽且位于所连接区内。
function c72228247.cfilter(c,lg)
	return c:IsType(TYPE_EFFECT) and lg:IsContains(c)
end
-- ③效果的发动条件函数：检查是否有效果怪兽特殊召唤至这张卡所连接区。【脚本缺陷/YGO396】第52行仅用GetLinkedGroup()检查，未处理特召后立刻离场的怪兽。
function c72228247.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实脚本缺陷/YGO396】此处仅通过e:GetHandler():GetLinkedGroup()获取当前连接区怪兽并用于检查eg，未配合GetLinkedZone(tp)与GetPreviousSequence()处理特殊召唤后立刻离场的怪兽（如彼岸怪兽自爆或被立即离场）。由于离场怪兽已不在GetLinkedGroup()返回的场上卡片组中，会导致③效果漏触发（参见#1051）。应在条件中结合GetLinkedZone与离场前区域信息一并判定。
	local lg=e:GetHandler():GetLinkedGroup()
	return eg:IsExists(c72228247.cfilter,1,nil,lg)
end
-- 检索过滤函数：卡名含有「圣像骑士」、属于怪兽卡且可以加入手卡。
function c72228247.thfilter(c)
	return c:IsSetCard(0x116) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ③效果的目标检查函数。
function c72228247.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认己方卡组中存在至少1只符合条件的「圣像骑士」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c72228247.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置当前连锁的操作信息：从己方卡组将1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ③效果的处理函数：从卡组检索1只「圣像骑士」怪兽加入手卡。
function c72228247.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方玩家发送选择加入手卡的卡片的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从己方卡组选择1只满足条件的「圣像骑士」怪兽。
	local g=Duel.SelectMatchingCard(tp,c72228247.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果原因将选中的怪兽加入其持有者手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示加入手卡的怪兽。
		Duel.ConfirmCards(1-tp,g)
	end
end
