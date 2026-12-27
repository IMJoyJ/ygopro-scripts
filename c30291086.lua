--メンタル・チューナー
-- 效果：
-- 这个卡名的效果1回合只能使用1次。
-- ①：可以从以下效果选择1个发动。
-- ●把光·暗属性怪兽各最多1只从自己的手卡·墓地除外才能发动。直到回合结束时这张卡的等级上升或者下降除外数量的数值。
-- ●以除外的自己的光·暗属性怪兽各最多1只为对象才能发动。那些怪兽回到墓地，直到回合结束时这张卡的等级上升或者下降回去数量的数值。
local s,id,o=GetID()
-- 初始化卡片效果：注册起动效果e1（①效果），限制同名卡1回合只能使用1次。
function s.initial_effect(c)
	-- ①：可以从以下效果选择1个发动。（●把光·暗属性怪兽各最多1只从自己的手卡·墓地除外才能发动。直到回合结束时这张卡的等级上升或者下降除外数量的数值。●以除外的自己的光·暗属性怪兽各最多1只为对象才能发动。那些怪兽回到墓地，直到回合结束时这张卡的等级上升或者下降回去数量的数值。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,4))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.lvtg)
	c:RegisterEffect(e1)
end
-- 定义第一个选项的代价过滤函数：筛选属性为光或暗且可作为代价除外的怪兽。
function s.costfilter(c)
	return c:IsAttribute(ATTRIBUTE_LIGHT+ATTRIBUTE_DARK)
		and c:IsAbleToRemoveAsCost()
end
-- 定义第二个选项的对象过滤函数：筛选除外区表侧表示、属性为光或暗且可以送去墓地的怪兽。
function s.tgfilter(c)
	return c:IsAttribute(ATTRIBUTE_LIGHT+ATTRIBUTE_DARK)
		and c:IsFaceup() and c:IsAbleToGrave()
end
-- 定义①效果的发动处理（Target）函数：判定两个选项能否发动、让玩家选择分支，并分别处理除外代价或取对象设置以及绑定对应的 Operation 函数。
function s.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(tp) and s.tgfilter(chkc) end
	-- 检查自己手卡·墓地是否存在至少1只满足条件的怪兽，用于判断第一个选项（除外分支）是否可用。
	local b1=Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil)
	-- 使用 IsExistingTarget 检查自己除外区是否存在至少1只可作为效果对象的满足条件的怪兽，用于判断第二个选项（回收分支）是否可用。
	local b2=Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_REMOVED,0,1,nil)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 and b2 then
		-- 当两个选项都可用时，让玩家在“除外手卡·墓地的怪兽”和“回收除外的怪兽”之间选择1个。
		op=Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1))  --"除外手卡·墓地的怪兽/回收除外的怪兽"
	elseif b1 then
		-- 仅第一个选项可用时，只提供“除外手卡·墓地的怪兽”选项。
		op=Duel.SelectOption(tp,aux.Stringid(id,0))  --"除外手卡·墓地的怪兽"
	else
		-- 仅第二个选项可用时，只提供“回收除外的怪兽”选项并将返回值加1以对应第二个分支。
		op=Duel.SelectOption(tp,aux.Stringid(id,1))+1  --"回收除外的怪兽"
	end
	if op==0 then
		e:SetProperty(0)
		e:SetCategory(0)
		-- 获取自己手卡·墓地中所有可作为代价除外的光·暗属性怪兽卡片组。
		local g=Duel.GetMatchingGroup(s.costfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,nil)
		-- 向玩家发送选择提示信息：“请选择要除外的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 让玩家从卡片组中选择1～2只属性互不相同（aux.dabcheck，即光·暗各最多1只）的怪兽。
		local sg=g:SelectSubGroup(tp,aux.dabcheck,false,1,2)
		-- 将选中的怪兽以表侧表示作为代价（REASON_COST）除外。
		Duel.Remove(sg,POS_FACEUP,REASON_COST)
		e:SetLabel(#sg)
		e:SetOperation(s.lvop1)
	else
		e:SetProperty(EFFECT_FLAG_CARD_TARGET)
		e:SetCategory(CATEGORY_TOGRAVE)
		-- 获取自己除外区所有符合 s.tgfilter 条件的卡片组（注意：此处未过滤 IsCanBeEffectTarget(e)，会导致后续 SetTargetCard 绕过对象抗性，详见第54行说明）。
		local g=Duel.GetMatchingGroup(s.tgfilter,tp,LOCATION_REMOVED,0,nil)
		-- 向玩家发送选择提示信息：“请选择要送去墓地的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		-- 让玩家从卡片组中选择1～2只属性互不相同（aux.dabcheck，即光·暗各最多1只）的怪兽。
		local sg=g:SelectSubGroup(tp,aux.dabcheck,false,1,2)
		-- 【确认脚本缺陷 YGO304 / Warning】将选中的卡片组 sg 设为当前连锁的对象。缺陷原因：候选组 g 由 Duel.GetMatchingGroup(s.tgfilter, ...) 取得，全程未经过 IsCanBeEffectTarget(e) 校验，而 Duel.SetTargetCard 底层不检查对象抗性；此外 chk==0 分支使用 Duel.IsExistingTarget 校验了抗性，造成判定前后不一致。实战影响：若存在赋予除外区卡片对象抗性的效果，可能绕过抗性选中非法对象。正确思路：在取组后追加 :Filter(Card.IsCanBeEffectTarget,nil,e) 或在过滤条件中校验对象抗性。（另：第56行 SetOperationInfo 传入了全集 g 而非选中组 sg。）
		Duel.SetTargetCard(sg)
		e:SetOperation(s.lvop2)
		-- 登记当前连锁的送去墓地操作信息（注：此处误传了全部候选组 g 而非实际取对象的 sg，但数量参数为1）。
		Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
	end
end
-- 定义第一个选项（除外分支）的效果处理函数：确认这张卡表侧表示在场且与效果关联后，按除外数量让玩家选择等级上升或下降并适用至回合结束。
function s.lvop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	local lv=e:GetLabel()
	local op=0
	if c:IsLevelBelow(lv) then
		-- 当这张卡的等级小于等于除外数量 lv 时，无法下降等级，故只提供“等级上升”选项。
		op=Duel.SelectOption(tp,aux.Stringid(id,2))  --"等级上升"
	else
		-- 当这张卡的等级大于 lv 时，让玩家在“等级上升”和“等级下降”之间选择。
		op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))  --"等级上升/等级下降"
	end
	-- 直到回合结束时这张卡的等级上升或者下降除外数量的数值。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_LEVEL)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
	if op==0 then
		e1:SetValue(lv)
	else
		e1:SetValue(-lv)
	end
	c:RegisterEffect(e1)
end
-- 定义第二个选项（回收分支）的效果处理函数：将仍与连锁关联的对象怪兽回到墓地，按实际回到墓地的数量让玩家选择这张卡的等级上升或下降并适用至回合结束。
function s.lvop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁中仍然有效且与本连锁关联的对象卡片组。
	local g=Duel.GetTargetsRelateToChain()
	-- 如果仍有有效对象，则将其以效果且回归墓地原因（REASON_EFFECT+REASON_RETURN）送去墓地并确认至少送去1张。
	if #g>0 and Duel.SendtoGrave(g,REASON_EFFECT+REASON_RETURN)>0
		and c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 统计刚才操作中实际位于墓地的怪兽数量，作为等级变动数值 lv。
		local lv=Duel.GetOperatedGroup():FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)
		local op=0
		if c:IsLevelBelow(lv) then
			-- 当这张卡的等级小于等于回去数量 lv 时，只提供“等级上升”选项。
			op=Duel.SelectOption(tp,aux.Stringid(id,2))  --"等级上升"
		else
			-- 当这张卡的等级大于 lv 时，让玩家在“等级上升”和“等级下降”之间选择。
			op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))  --"等级上升/等级下降"
		end
		-- 直到回合结束时这张卡的等级上升或者下降回去数量的数值。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
		if op==0 then
			e1:SetValue(lv)
		else
			e1:SetValue(-lv)
		end
		c:RegisterEffect(e1)
	end
end
