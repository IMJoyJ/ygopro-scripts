--マグマッチョ・ドラゴン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从自己墓地把最多3只炎属性怪兽除外才能发动。这张卡的攻击力直到回合结束时上升除外数量×400。
-- ②：这张卡在墓地存在的状态，自己场上的表侧表示的炎属性怪兽被效果破坏的场合才能发动。这张卡特殊召唤。那之后，自己抽1张。这个效果特殊召唤的这张卡从场上离开的场合除外。
function c50951254.initial_effect(c)
	-- ①：从自己墓地把最多3只炎属性怪兽除外才能发动。这张卡的攻击力直到回合结束时上升除外数量×400。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(50951254,0))  --"攻击力上升"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,50951254)
	e1:SetCost(c50951254.atkcost)
	e1:SetOperation(c50951254.atkop)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的状态，自己场上的表侧表示的炎属性怪兽被效果破坏的场合才能发动。这张卡特殊召唤。那之后，自己抽1张。这个效果特殊召唤的这张卡从场上离开的场合除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(50951254,1))  --"这张卡特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_GRAVE)
	-- 【脚本缺陷 YGO327】e2:SetCountLimit 使用了与本卡(50951254)无关的卡号 86346363，疑似复制粘贴遗漏修改 HOPT 卡号。实际影响：会导致岩浆猛汉龙②效果与卡号 86346363 的卡片错误共享1回合1次限制，且本卡②效果自身的同名卡限制也错位。正确思路：应改为本卡对应的独立 HOPT 卡号（如 50951255 或 50951254+100）。
	e2:SetCountLimit(1,86346363)
	e2:SetCondition(c50951254.spcon)
	e2:SetTarget(c50951254.sptg)
	e2:SetOperation(c50951254.spop)
	c:RegisterEffect(e2)
end
-- 过滤自己墓地中可作为代价除外的炎属性怪兽。
function c50951254.costfilter(c,tp)
	return c:IsAttribute(ATTRIBUTE_FIRE) and c:IsAbleToRemoveAsCost()
end
-- 定义①效果的发动代价：从自己墓地选择1至3只炎属性怪兽除外，并将实际除外数量记录到效果标签中。
function c50951254.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己墓地至少存在1只可作为代价除外的炎属性怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c50951254.costfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向己方玩家发送选择要除外的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 获取自己墓地中所有满足代价条件的炎属性怪兽卡片组。
	local g=Duel.GetMatchingGroup(c50951254.costfilter,tp,LOCATION_GRAVE,0,nil)
	local sg=g:Select(tp,1,3,nil)
	-- 将选中的1至3只炎属性怪兽表侧除外作为代价，并将实际除外的数量存入效果的 Label 中。
	e:SetLabel(Duel.Remove(sg,POS_FACEUP,REASON_COST))
end
-- 定义①效果的处理：读取除外数量，若这张卡仍表侧表示且与效果保持联系，则令其攻击力直到回合结束时上升除外数量×400。
function c50951254.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=e:GetLabel()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 这张卡的攻击力直到回合结束时上升除外数量×400。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(ct*400)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
-- 过滤满足②效果诱发条件的卡：此前在自己怪兽区表侧表示存在、场上原本属性含炎属性、且因效果被破坏的怪兽。
function c50951254.sfilter(c,tp)
	return c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousControler(tp)
		and bit.band(c:GetPreviousAttributeOnField(),ATTRIBUTE_FIRE)~=0
		and c:IsReason(REASON_EFFECT) and c:IsPreviousLocation(LOCATION_MZONE)
end
-- ②效果的发动条件检查：被破坏的卡组中存在符合条件的自己怪兽，且不包含正在墓地发动的这张卡自身。
function c50951254.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c50951254.sfilter,1,nil,tp) and not eg:IsContains(e:GetHandler())
end
-- ②效果的对象与处理信息设置：检查怪兽区是否有空位以及自身是否可特殊召唤，并设置抽卡和特殊召唤的操作信息。
function c50951254.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己怪兽区至少有1个空位，且这张卡可以从墓地特殊召唤。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 【脚本缺陷 YGO360】非必发效果在 sptg 顶层无条件声明了 CATEGORY_DRAW 且 spop 必执行 Duel.Draw(tp,1,REASON_EFFECT)，但 chk==0 分支缺少 Duel.IsPlayerCanDraw(tp,1) 检查。实际影响：卡组为0张或受不能抽卡限制时仍可能非法空发。正确思路：应在 chk==0 中补充 and Duel.IsPlayerCanDraw(tp,1)。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
	-- 向引擎登记本效果包含将自身特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义②效果的处理：若自身与效果保持联系并成功表侧特殊召唤，则附加离场时除外的永续重定向效果，那之后自己抽1张。
function c50951254.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认这张卡仍与效果保持联系，并将其表侧特殊召唤到自己场上，判断是否特召成功。
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 那之后，自己抽1张。这个效果特殊召唤的这张卡从场上离开的场合除外。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1,true)
		-- 以效果原因让己方玩家抽1张卡。
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
