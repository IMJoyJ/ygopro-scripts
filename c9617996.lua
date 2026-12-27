--レグレクス・パラディオン
-- 效果：
-- 包含「圣像骑士」怪兽的效果怪兽2只
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：这张卡的攻击力上升这张卡所连接区的怪兽的原本攻击力数值。
-- ②：这张卡所连接区的怪兽不能攻击。
-- ③：这张卡所连接区有效果怪兽特殊召唤的场合才能发动。从卡组把1张「圣像骑士」魔法·陷阱卡加入手卡。
function c9617996.initial_effect(c)
	-- 定义连接召唤手续：使用2只效果怪兽作为连接素材，且需通过c9617996.lcheck检查（至少包含1只「圣像骑士」怪兽）
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT),2,2,c9617996.lcheck)
	c:EnableReviveLimit()
	-- ①：这张卡的攻击力上升这张卡所连接区的怪兽的原本攻击力数值。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(c9617996.atkval)
	c:RegisterEffect(e1)
	-- ②：这张卡所连接区的怪兽不能攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetTarget(c9617996.antg)
	c:RegisterEffect(e2)
	-- ③：这张卡所连接区有效果怪兽特殊召唤的场合才能发动。从卡组把1张「圣像骑士」魔法·陷阱卡加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(9617996,0))
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetCountLimit(1,9617996)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c9617996.thcon)
	e3:SetTarget(c9617996.thtg)
	e3:SetOperation(c9617996.thop)
	c:RegisterEffect(e3)
end
-- 连接素材追加检查：素材组g中至少包含1只卡名含有「圣像骑士」(0x116)字段的怪兽
function c9617996.lcheck(g,lc)
	return g:IsExists(Card.IsLinkSetCard,1,nil,0x116)
end
-- 计算攻击力上升值：筛选这张卡所连接区内的表侧表示怪兽，返回它们的原本攻击力总和
function c9617996.atkval(e,c)
	local g=e:GetHandler():GetLinkedGroup():Filter(Card.IsFaceup,nil)
	return g:GetSum(Card.GetBaseAttack)
end
-- 确定不能攻击的对象：返回这张卡所连接区是否包含怪兽c
function c9617996.antg(e,c)
	return e:GetHandler():GetLinkedGroup():IsContains(c)
end
-- 判断怪兽c是否为效果怪兽且位于连接区卡片组lg内
function c9617996.cfilter(c,lg)
	return c:IsType(TYPE_EFFECT) and lg:IsContains(c)
end
-- ③效果发动条件：获取这张卡所连接区的卡片组，检查特殊召唤成功的怪兽组eg中是否存在满足c9617996.cfilter的卡（存在真实缺陷，详见第52行诊断注释）
function c9617996.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实缺陷 / YGO396】此处仅通过 e:GetHandler():GetLinkedGroup() 获取当前连接区卡片组来检查 eg。由于③效果是场合型诱发效果(EFFECT_FLAG_DELAY)，若被特殊召唤到连接区的效果怪兽在诱发窗口到来前立刻离场（如彼岸怪兽自爆或被其他连锁破坏/解放），GetLinkedGroup() 中已不再包含该怪兽，会导致 lg:IsContains(c) 返回 false 而漏触发。正确思路：结合 GetLinkedZone 获取连接区位置掩码，在 cfilter 中区分怪兽仍在场上（检查当前控制者与 GetSequence()）和已离场（检查 GetPreviousLocation()、GetPreviousControler() 与 GetPreviousSequence()）来判定其特殊召唤时是否位于连接区。
	local lg=e:GetHandler():GetLinkedGroup()
	return eg:IsExists(c9617996.cfilter,1,nil,lg)
end
-- 检索目标过滤：卡名含有「圣像骑士」(0x116)的魔法卡或陷阱卡，且能够加入手卡
function c9617996.thfilter(c)
	return c:IsSetCard(0x116) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
-- ③效果发动时对象/信息处理：检查卡组是否存在可检索的「圣像骑士」魔陷并设置操作信息
function c9617996.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在满足c9617996.thfilter的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c9617996.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记操作信息：预计从自己卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ③效果处理：提示玩家选择1张「圣像骑士」魔陷加入手卡并给对方确认
function c9617996.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己玩家发送选择卡片的提示信息（请选择要加入手牌的卡）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1张满足c9617996.thfilter的卡
	local g=Duel.SelectMatchingCard(tp,c9617996.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡以效果原因加入持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示刚加入手卡的卡片
		Duel.ConfirmCards(1-tp,g)
	end
end
