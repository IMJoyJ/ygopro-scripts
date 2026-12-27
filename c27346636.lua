--剣闘獣ヘラクレイノス
-- 效果：
-- 「剑斗兽 绳斗」＋名字带有「剑斗兽」的怪兽×2
-- 让自己场上的上记的卡回到卡组的场合才能从额外卡组特殊召唤（不需要「融合」魔法卡）。只要这张卡在场上表侧表示存在，可以通过丢弃1张手卡，魔法·陷阱卡的发动无效并破坏。
-- 初始化卡片效果（判定：静态分析报告 YGO259 缺失「融合」0x46 字段属误报。卡文提及『不需要「融合」魔法卡』仅是说明接触融合的召唤方式，不涉及检索或判定 0x46 字段；脚本已通过 AddContactFusionProcedure 实现接触融合，并用 splimit 禁止常规融合召唤。）
function c27346636.initial_effect(c)
	c:EnableReviveLimit()
	-- 注册融合素材要求：「剑斗兽 绳斗」(78868776) ＋「剑斗兽」(0x1019) 怪兽×2（允许替代素材）
	aux.AddFusionProcCodeFun(c,78868776,aux.FilterBoolFunction(Card.IsFusionSetCard,0x1019),2,true,true)
	-- 注册接触融合召唤手续：将自己场上满足 cfilter 的上记素材送回卡组（额外怪兽送回额外卡组）以从额外卡组特殊召唤
	aux.AddContactFusionProcedure(c,c27346636.cfilter,LOCATION_ONFIELD,0,aux.ContactFusionSendToDeck(c))
	-- 让自己场上的上记的卡回到卡组的场合才能从额外卡组特殊召唤（不需要「融合」魔法卡）。（限制从额外卡组只能通过接触融合特殊召唤，不能用常规融合召唤出场）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(c27346636.splimit)
	c:RegisterEffect(e1)
	-- 只要这张卡在场上表侧表示存在，可以通过丢弃1张手卡，魔法·陷阱卡的发动无效并破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(27346636,0))  --"无效发动并破坏"
	e3:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e3:SetCode(EVENT_CHAINING)
	e3:SetCondition(c27346636.discon)
	e3:SetCost(c27346636.discost)
	e3:SetTarget(c27346636.distg)
	e3:SetOperation(c27346636.disop)
	c:RegisterEffect(e3)
end
-- 特殊召唤条件判定：仅当这张卡不在额外卡组时（即已正规接触融合出场后）允许以其他方式特殊召唤
function c27346636.splimit(e,se,sp,st)
	return e:GetHandler():GetLocation()~=LOCATION_EXTRA
end
-- 接触融合素材过滤函数：判定卡片是否为「剑斗兽 绳斗」或「剑斗兽」怪兽，且能作为代价返回卡组/额外卡组
function c27346636.cfilter(c)
	return (c:IsFusionCode(78868776) or c:IsFusionSetCard(0x1019) and c:IsType(TYPE_MONSTER))
		and c:IsAbleToDeckOrExtraAsCost()
end
-- 无效发动条件：这张卡未处于战斗破坏确定状态，对方或自己发动了魔法·陷阱卡（EFFECT_TYPE_ACTIVATE），且该连锁可以被无效
function c27346636.discon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
		-- 确认连锁效果属于魔法·陷阱卡的发动类型且当前连锁可被无效
		and re:IsHasType(EFFECT_TYPE_ACTIVATE) and Duel.IsChainNegatable(ev)
end
-- 代价检查与支付：检查手卡是否存在至少1张可丢弃的其他手卡，并在发动时丢弃1张作为代价
function c27346636.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：确认自己手卡存在至少1张可丢弃的卡（排除这张卡本身）
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	-- 从自己手卡以代价方式丢弃1张满足可丢弃条件的卡
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- 效果对象与操作信息函数：无须取对象，设置无效发动及（若对方卡片可破坏且仍与效果相关）破坏的操作信息
function c27346636.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：告知引擎本次效果将无效连锁发动卡片 eg
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 设置操作信息：告知引擎本次效果将破坏连锁发动卡片 eg
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 效果处理函数：确认自身仍在场上表侧表示且与效果相关，无效该魔法·陷阱卡的发动并破坏之
function c27346636.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	-- 执行无效连锁发动操作，若成功且对方发动卡仍与效果 re 保持联系则继续破坏
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 以效果原因破坏被无效发动的魔法·陷阱卡 eg
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
