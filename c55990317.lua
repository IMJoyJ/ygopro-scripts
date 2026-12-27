--神碑の翼フギン
-- 效果：
-- 「神碑」怪兽×2
-- ①：这张卡从额外卡组的特殊召唤成功的场合，丢弃1张手卡才能发动。从卡组把1张「神碑」场地魔法卡加入手卡。
-- ②：这张卡以外的自己场上的卡被效果破坏的场合，可以作为代替把场上的这张卡除外。
-- ③：场上的这张卡被战斗·效果破坏的场合发动。这张卡回到持有者的额外卡组。
function c55990317.initial_effect(c)
	c:EnableReviveLimit()
	-- 融合召唤手续：指定素材为「神碑」怪兽×2（允许融合替代）
	aux.AddFusionProcFunRep(c,aux.FilterBoolFunction(Card.IsFusionSetCard,0x17f),2,true)
	-- ①：这张卡从额外卡组的特殊召唤成功的场合，丢弃1张手卡才能发动。从卡组把1张「神碑」场地魔法卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(55990317,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCondition(c55990317.thcon)
	e1:SetCost(c55990317.thcost)
	e1:SetTarget(c55990317.thtg)
	e1:SetOperation(c55990317.thop)
	c:RegisterEffect(e1)
	-- ②：这张卡以外的自己场上的卡被效果破坏的场合，可以作为代替把场上的这张卡除外。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(c55990317.desreptg)
	e2:SetValue(c55990317.desrepval)
	e2:SetOperation(c55990317.desrepop)
	c:RegisterEffect(e2)
	-- ③：场上的这张卡被战斗·效果破坏的场合发动。这张卡回到持有者的额外卡组。
	local e3=Effect.CreateEffect(c)
	-- 【严重脚本缺陷/YGO324】复制粘贴漏改变量名：此处e1已完成注册，本意应为e3:SetDescription(aux.Stringid(55990317,1))，误写为e1导致覆盖了①效果e1的描述文本（将其显示为③效果的描述），同时使③效果e3缺失自身描述
	e1:SetDescription(aux.Stringid(55990317,1))
	e3:SetCategory(CATEGORY_TOEXTRA)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCondition(c55990317.tecon)
	e3:SetTarget(c55990317.tetg)
	e3:SetOperation(c55990317.teop)
	c:RegisterEffect(e3)
end
-- ①效果发动条件：此卡是从额外卡组特殊召唤成功的
function c55990317.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonLocation(LOCATION_EXTRA)
end
-- ①效果cost：检查并丢弃1张手卡
function c55990317.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查手卡中是否存在可丢弃的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 选择并丢弃1张手卡作为发动cost
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- 过滤卡组中可加入手卡的「神碑」场地魔法卡
function c55990317.thfilter(c)
	return c:IsSetCard(0x17f) and c:IsType(TYPE_FIELD) and c:IsAbleToHand()
end
-- ①效果发动校验：确认卡组存在满足条件的「神碑」场地魔法卡并登记检索信息
function c55990317.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查卡组是否存在可加入手卡的「神碑」场地魔法卡
	if chk==0 then return Duel.IsExistingMatchingCard(c55990317.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记从卡组将1张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果处理：从卡组选择1张「神碑」场地魔法卡加入手卡并给对方确认
function c55990317.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从卡组选择1张「神碑」场地魔法卡
	local g=Duel.SelectMatchingCard(tp,c55990317.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将所选场地魔法卡加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 给对方确认加入手卡的场地魔法卡
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 代破目标过滤：自己场上因效果被破坏（且非代破）的卡
function c55990317.repfilter(c,tp)
	return c:IsControler(tp) and c:IsOnField()
		and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
-- ②效果代破判定：检查存在可代破的目标且此卡自身可除外、未处于已确定破坏或战破状态
function c55990317.desreptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return eg:IsExists(c55990317.repfilter,1,nil,tp)
		and c:IsAbleToRemove() and not c:IsStatus(STATUS_DESTROY_CONFIRMED+STATUS_BATTLE_DESTROYED) end
	-- 询问玩家是否适用此卡的代替破坏效果
	return Duel.SelectEffectYesNo(tp,c,96)
end
-- ②效果代破适用值：判断传入的卡c是否符合代破保护条件
function c55990317.desrepval(e,c)
	return c55990317.repfilter(c,e:GetHandlerPlayer())
end
-- ②效果代破处理：提示卡片发动并将场上的此卡自身表侧除外作为代替
function c55990317.desrepop(e,tp,eg,ep,ev,re,r,rp)
	-- 向双方提示此卡发动了代替破坏效果的动画
	Duel.Hint(HINT_CARD,0,55990317)
	-- 以效果代破原因将场上的此卡表侧除外
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT+REASON_REPLACE)
end
-- ③效果发动条件：此卡从场上被战斗或效果破坏
function c55990317.tecon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_EFFECT+REASON_BATTLE) and c:IsPreviousLocation(LOCATION_ONFIELD)
end
-- ③效果对象与信息：必发效果始终返回true，并登记自身回额外卡组的操作信息
function c55990317.tetg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记将此卡自身返回持有者额外卡组的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,e:GetHandler(),1,0,0)
end
-- ③效果处理：若此卡仍与效果有联系，将其返回持有者的额外卡组
function c55990317.teop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 以效果将此卡返回持有者的额外卡组
		Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
