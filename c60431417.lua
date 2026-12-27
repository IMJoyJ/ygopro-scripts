--黄昏の双龍
-- 效果：
-- ①：自己场上有「惩戒之龙」存在的场合，以自己墓地1只「裁决之龙」为对象才能发动。那只怪兽加入手卡。那之后，从自己卡组上面把4张卡送去墓地。
-- ②：这张卡被「光道」怪兽的效果从卡组送去墓地的场合，以自己墓地1只「惩戒之龙」为对象才能发动。那只怪兽加入手卡。那之后，从自己卡组上面把4张卡除外。
function c60431417.initial_effect(c)
	-- ①：自己场上有「惩戒之龙」存在的场合，以自己墓地1只「裁决之龙」为对象才能发动。那只怪兽加入手卡。那之后，从自己卡组上面把4张卡送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_DECKDES)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCondition(c60431417.condition)
	e1:SetTarget(c60431417.target)
	e1:SetOperation(c60431417.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡被「光道」怪兽的效果从卡组送去墓地的场合，以自己墓地1只「惩戒之龙」为对象才能发动。那只怪兽加入手卡。那之后，从自己卡组上面把4张卡除外。（注：脚本漏写了EFFECT_FLAG_CARD_TARGET，见第19行说明）
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	-- 【真实缺陷 / YGO301】此处仅设置了EFFECT_FLAG_DELAY，漏写了EFFECT_FLAG_CARD_TARGET。②效果卡文明确「以自己墓地1只「惩戒之龙」为对象才能发动」，且thtg调用了chkc/Duel.IsExistingTarget/Duel.SelectTarget、thop调用了Duel.GetFirstTarget()；缺少该标志会导致引擎不把e2当作取对象效果处理（跳过取对象抗性、对象转移与对象关联判定）。正确写法应为e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)。
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCondition(c60431417.thcon)
	e2:SetTarget(c60431417.thtg)
	e2:SetOperation(c60431417.thop)
	c:RegisterEffect(e2)
end
-- 定义过滤函数cfilter：筛选表侧表示的「惩戒之龙」（卡号19959563）
function c60431417.cfilter(c)
	return c:IsFaceup() and c:IsCode(19959563)
end
-- 定义效果e1的发动条件函数condition，检查自己怪兽区是否存在表侧表示的「惩戒之龙」
function c60431417.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判定自己怪兽区是否有至少1只满足cfilter的怪兽
	return Duel.IsExistingMatchingCard(c60431417.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 定义过滤函数filter：筛选可加入手卡的「裁决之龙」（卡号57774843）
function c60431417.filter(c)
	return c:IsCode(57774843) and c:IsAbleToHand()
end
-- 定义效果e1的target函数，校验对象转移与发动条件（墓地有「裁决之龙」且能堆墓4张）
function c60431417.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c60431417.filter(chkc) end
	-- 检查自己墓地是否存在至少1只满足filter且可成为对象的「裁决之龙」
	if chk==0 then return Duel.IsExistingTarget(c60431417.filter,tp,LOCATION_GRAVE,0,1,nil)
		-- 同时检查自己玩家是否能从卡组顶端送4张卡去墓地
		and Duel.IsPlayerCanDiscardDeck(tp,4) end
	-- 向玩家tp发送选择提示：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家tp从自己墓地选择1只满足filter的「裁决之龙」作为效果对象
	local g=Duel.SelectTarget(tp,c60431417.filter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 声明当前连锁包含将所选怪兽加入手卡的CATEGORY_TOHAND操作信息（数量1）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	-- 声明当前连锁包含从自己卡组顶端送4张卡去墓地的CATEGORY_DECKDES操作信息
	Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,4)
end
-- 定义效果e1的activate函数：将对象「裁决之龙」加入手卡，那之后从卡组上面把4张卡送去墓地
function c60431417.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁取对象的怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 若tc仍与效果相关且成功加入手卡
	if tc:IsRelateToEffect(e) and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then
		-- 中断当前效果处理时点，使后续堆墓4张视为「那之后」的不同时处理
		Duel.BreakEffect()
		-- 以效果原因从自己卡组最上方把4张卡送去墓地
		Duel.DiscardDeck(tp,4,REASON_EFFECT)
	end
end
-- 定义效果e2的发动条件函数thcon：检查本卡之前位于卡组、被「光道」怪兽的效果因效果原因送去墓地
function c60431417.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_DECK) and re:IsActiveType(TYPE_MONSTER) and re:GetHandler():IsSetCard(0x38)
		and bit.band(r,REASON_EFFECT)~=0
end
-- 定义过滤函数thfilter：筛选可加入手卡的「惩戒之龙」（卡号19959563）
function c60431417.thfilter(c)
	return c:IsCode(19959563) and c:IsAbleToHand()
end
-- 定义效果e2的thtg函数，校验对象转移、卡组顶端4张可除外及墓地有「惩戒之龙」可选
function c60431417.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c60431417.thfilter(chkc) end
	-- 获取自己卡组最上方的4张卡组成的卡片组rg
	local rg=Duel.GetDecktopGroup(tp,4)
	-- 检查自己墓地是否存在至少1只满足thfilter且可成为对象的「惩戒之龙」
	if chk==0 then return Duel.IsExistingTarget(c60431417.thfilter,tp,LOCATION_GRAVE,0,1,nil)
		and rg:FilterCount(Card.IsAbleToRemove,nil)==4 end
	-- 向玩家tp发送选择提示：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家tp从自己墓地选择1只满足thfilter的「惩戒之龙」作为效果对象
	local g=Duel.SelectTarget(tp,c60431417.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 声明当前连锁包含将所选怪兽加入手卡的CATEGORY_TOHAND操作信息（数量1）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	-- 声明当前连锁包含将卡组顶端4张卡rg除外的CATEGORY_REMOVE操作信息（数量4）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,rg,4,0,0)
end
-- 定义效果e2的thop函数：将对象「惩戒之龙」加入手卡，那之后从卡组上面把4张卡除外
function c60431417.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁取对象的怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 若tc仍与效果相关且成功加入手卡
	if tc:IsRelateToEffect(e) and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then
		-- 中断当前效果处理时点，使后续除外4张视为「那之后」的不同时处理
		Duel.BreakEffect()
		-- 重新获取自己卡组最上方的4张卡rg
		local rg=Duel.GetDecktopGroup(tp,4)
		-- 禁用紧接着的除外操作触发洗切卡组检测（避免因从卡组取卡而洗卡）
		Duel.DisableShuffleCheck()
		-- 以效果原因将卡组最上方4张卡rg表侧表示除外
		Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
	end
end
