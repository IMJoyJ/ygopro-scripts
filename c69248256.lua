--相剣大師－赤霄
-- 效果：
-- 调整＋调整以外的幻龙族怪兽1只以上
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：这张卡同调召唤的场合才能发动。从卡组选1张「相剑」卡加入手卡或除外。
-- ②：自己·对方回合，从自己的手卡·墓地把1张「相剑」卡或者1只幻龙族怪兽除外，以场上1只其他的效果怪兽为对象才能发动。那只怪兽的效果直到回合结束时无效。
function c69248256.initial_effect(c)
	-- 添加同调召唤手续：调整1只＋调整以外的幻龙族怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(Card.IsRace,RACE_WYRM),1)
	c:EnableReviveLimit()
	-- ①：这张卡同调召唤的场合才能发动。从卡组选1张「相剑」卡加入手卡或除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(69248256,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,69248256)
	e1:SetCondition(c69248256.thcon)
	e1:SetTarget(c69248256.thtg)
	e1:SetOperation(c69248256.thop)
	c:RegisterEffect(e1)
	-- ②：自己·对方回合，从自己的手卡·墓地把1张「相剑」卡或者1只幻龙族怪兽除外，以场上1只其他的效果怪兽为对象才能发动。那只怪兽的效果直到回合结束时无效。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(69248256,1))
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,69248256)
	e2:SetCost(c69248256.discost)
	e2:SetTarget(c69248256.distg)
	e2:SetOperation(c69248256.disop)
	c:RegisterEffect(e2)
end
-- 定义①效果的发动条件函数：检查这张卡是否是通过同调召唤特殊召唤的
function c69248256.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- 定义①效果的卡组过滤函数：检查是否为「相剑」（0x16b）卡且可以加入手卡或可以除外
function c69248256.filter(c)
	return c:IsSetCard(0x16b) and (c:IsAbleToHand() or c:IsAbleToRemove())
end
-- 定义①效果的目标函数：检查自己卡组中是否存在满足条件的「相剑」卡
function c69248256.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：自己卡组须至少存在1张可加入手卡或可除外的「相剑」卡
	if chk==0 then return Duel.IsExistingMatchingCard(c69248256.filter,tp,LOCATION_DECK,0,1,nil) end
end
-- 定义①效果的处理函数：从卡组选1张「相剑」卡，根据是否两者皆可执行让玩家选择加入手卡并展示，或表侧表示除外
function c69248256.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择要操作卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
	-- 从自己卡组选择1张满足条件的「相剑」卡
	local g=Duel.SelectMatchingCard(tp,c69248256.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()<=0 then return end
	local tc=g:GetFirst()
	-- 若选中的卡可以加入手卡，且不能除外或玩家选择加入手卡选项（1190），则执行加入手卡分支
	if tc:IsAbleToHand() and (not tc:IsAbleToRemove() or Duel.SelectOption(tp,1190,1192)==0) then
		-- 将选中的「相剑」卡以效果原因加入自己手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		-- 将加入手卡的卡片展示给对方确认
		Duel.ConfirmCards(1-tp,tc)
	else
		-- 否则将选中的「相剑」卡以效果原因表侧表示除外
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end
-- 定义②效果的代价过滤函数：检查是否为「相剑」卡或幻龙族怪兽，且可以作为代价除外
function c69248256.costfilter(c)
	return (c:IsSetCard(0x16b) or (c:IsRace(RACE_WYRM) and c:IsType(TYPE_MONSTER))) and c:IsAbleToRemoveAsCost()
end
-- 定义②效果的发动代价函数：从自己手卡·墓地选择1张满足条件的卡并表侧表示除外
function c69248256.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价检查：自己手卡·墓地须至少存在1张可作为代价除外的「相剑」卡或幻龙族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c69248256.costfilter,tp,LOCATION_GRAVE+LOCATION_HAND,0,1,nil) end
	-- 向自己发送选择要除外卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己手卡·墓地选择1张满足条件的卡
	local g=Duel.SelectMatchingCard(tp,c69248256.costfilter,tp,LOCATION_GRAVE+LOCATION_HAND,0,1,1,nil)
	-- 将选中的卡以代价原因表侧表示除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 定义②效果的目标函数：以场上1只其他可被无效的效果怪兽为对象（注：if chkc校验漏排自身，存在YGO304缺陷）
function c69248256.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验函数存在真实脚本缺陷YGO304：缺少 chkc~=e:GetHandler() 自身排除条件，与同函数 IsExistingTarget/SelectTarget 排除 e:GetHandler() 及卡文「场上1只其他的效果怪兽」不一致；若遭遇暗迁士等转移对象效果，可能将对象错误转移至赤霄自身，正确写法应补充 chkc~=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and aux.NegateEffectMonsterFilter(chkc) end
	-- 发动条件检查：双方怪兽区须存在除这张卡自身外至少1只可被无效的表侧表示效果怪兽
	if chk==0 then return Duel.IsExistingTarget(aux.NegateEffectMonsterFilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler()) end
	-- 向自己发送选择要无效卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 从双方怪兽区选择除这张卡自身外1只可被无效的表侧表示效果怪兽作为对象
	Duel.SelectTarget(tp,aux.NegateEffectMonsterFilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,e:GetHandler())
end
-- 定义②效果的处理函数：若对象怪兽仍表侧表示且与效果关联，则无效其相关连锁并使其效果直到回合结束时无效
function c69248256.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 使与对象怪兽相关的连锁效果无效化（在覆盖等RESET_TURN_SET时重置）
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 那只怪兽的效果直到回合结束时无效（施加EFFECT_DISABLE禁用表侧效果）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 那只怪兽的效果直到回合结束时无效（施加EFFECT_DISABLE_EFFECT无效已发动/适用中的效果）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
	end
end
