--レアル・ジェネクス・ヴィンディカイト
-- 效果：
-- 「次世代」调整＋调整以外的风属性怪兽1只以上
-- ①：对方怪兽不能选择这张卡作为攻击对象。
-- ②：这张卡战斗破坏对方怪兽时才能发动。从卡组把1只「次世代」怪兽加入手卡。
function c73483491.initial_effect(c)
	-- 为这张同调怪兽添加同调召唤手续：1只「次世代」(0x2)调整＋1只以上调整以外的风属性怪兽
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0x2),aux.NonTuner(Card.IsAttribute,ATTRIBUTE_WIND),1)
	c:EnableReviveLimit()
	-- ①：对方怪兽不能选择这张卡作为攻击对象。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_CANNOT_BE_BATTLE_TARGET)
	-- 使用 aux.imval1 作为不能成为攻击对象的判定函数，对方怪兽未免疫此效果时不能选择这张卡作为攻击对象
	e1:SetValue(aux.imval1)
	c:RegisterEffect(e1)
	-- ②：这张卡战斗破坏对方怪兽时才能发动。从卡组把1只「次世代」怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(73483491,0))  --"检索"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_DESTROYING)
	e2:SetCondition(c73483491.thcon)
	e2:SetTarget(c73483491.thtg)
	e2:SetOperation(c73483491.thop)
	c:RegisterEffect(e2)
end
-- 发动条件：这张卡仍与本次战斗关联，且被战斗破坏的对象属于怪兽卡
function c73483491.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsRelateToBattle() and c:GetBattleTarget():IsType(TYPE_MONSTER)
end
-- 定义检索过滤函数：筛出卡组中满足条件的卡片（【缺陷】缺少怪兽卡类型判定，详见第31行诊断）
function c73483491.filter(c)
	-- 【真实潜在缺陷/YGO264】卡文限定检索「次世代」怪兽，但此处仅判定 IsSetCard(0x2) 和 IsAbleToHand()，缺少 c:IsType(TYPE_MONSTER)。一旦该字段存在或后续扩充「次世代」魔法·陷阱卡，将会把魔陷卡也误检加入手卡；正确写法应改为 return c:IsSetCard(0x2) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
	return c:IsSetCard(0x2) and c:IsAbleToHand()
end
-- 发动目标检测与操作信息设置：确认卡组存在可检索卡片，并登记从卡组加入手卡的操作信息
function c73483491.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：判断自己卡组中是否至少存在1张满足 c73483491.filter 条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c73483491.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置当前连锁的操作信息：预计从自己卡组把1张卡加入手卡（用于灰流丽等效果的连锁检测）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 效果处理：让玩家从卡组选择1张满足过滤条件的卡，加入手卡并向对方展示确认
function c73483491.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示信息：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1张满足 c73483491.filter 条件的卡放入卡片组 g
	local g=Duel.SelectMatchingCard(tp,c73483491.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果为原因将选中的卡 g 加入原持有者的手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示确认已加入手卡的卡 g
		Duel.ConfirmCards(1-tp,g)
	end
end
