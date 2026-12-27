--終戒超獸－ヴァルドラス
-- 效果：
-- 10星怪兽×2只以上
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：对方把效果发动时，把这张卡1个超量素材取除才能发动。那个发动无效。那之后，可以把这张卡1个超量素材取除。那个场合，再把场上1张卡破坏。
-- ②：持有超量素材的这张卡攻击的伤害步骤开始时才能发动。场上1张卡破坏。
-- ③：超量召唤的这张卡被破坏的场合才能发动。场上1张卡破坏。
local s,id,o=GetID()
-- 注册「终戒超兽-武尔德拉斯」的超量召唤手续、苏生限制以及①②③三个效果
function s.initial_effect(c)
	-- 添加超量召唤手续：等级10怪兽2只以上（上限99只）
	aux.AddXyzProcedure(c,nil,10,2,nil,nil,99)
	c:EnableReviveLimit()
	-- ①：对方把效果发动时，把这张卡1个超量素材取除才能发动。那个发动无效。那之后，可以把这张卡1个超量素材取除。那个场合，再把场上1张卡破坏。[注/YGO261] 第13行 e1:SetDescription 误用了 aux.Stringid(id,1)（破坏场上的卡），应改为 idx=0（无效对方效果）；[注/YGO402] 第14行 SetCategory 漏掉了 CATEGORY_DESTROY。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))  --"破坏场上的卡"
	e1:SetCategory(CATEGORY_NEGATE)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.discon)
	e1:SetCost(s.discost)
	e1:SetTarget(s.distg)
	e1:SetOperation(s.disop)
	c:RegisterEffect(e1)
	-- ②：持有超量素材的这张卡攻击的伤害步骤开始时才能发动。场上1张卡破坏。
	local e2=Effect.CreateEffect(c)
	-- ③：超量召唤的这张卡被破坏的场合才能发动。场上1张卡破坏。
	e2:SetDescription(aux.Stringid(id,1))  --"破坏场上的卡"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_START)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.descon1)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
	-- [脚本缺陷/YGO261] e2 与 e1 共用了 aux.Stringid(70636044,1)（破坏场上的卡），而 CDB 存在未引用的文本槽 idx=0（无效对方效果）。实质是第 13 行 e1（无效对方效果）复制时忘记改回索引 0。实际影响：发动①效果无效对方效果时界面描述会错误显示为「破坏场上的卡」。正确思路：将第 13 行 e1:SetDescription 改为 aux.Stringid(id,0)。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"破坏场上的卡"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCountLimit(1,id+o*2)
	e3:SetCondition(s.descon2)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
end
-- ①效果发动条件：这张卡未被战斗破坏确定、对方连锁发动且该发动可被无效
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查这张卡是否未被战斗破坏确定，以及当前连锁的发动能否被无效
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and Duel.IsChainNegatable(ev)
		and ep==1-tp
end
-- ①效果代价：检查并取除这张卡1个超量素材
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ①效果发动检查与操作信息设置：确认可发动并设置无效发动的操作信息（注：未包含后续可选破坏的 CATEGORY_DESTROY 信息）
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁使对方效果发动无效的操作信息
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
-- ①效果处理：使对方效果发动无效；成功后若场上有卡且可再取除1个超量素材，可选取除素材并破坏场上1张卡
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 使目标连锁（ev）的发动无效，若无效成功则继续后续可选处理
	if Duel.NegateActivation(ev) then
		-- 检查场上是否至少有1张卡存在
		if Duel.GetMatchingGroupCount(Card.IsOnField,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)>0
			and c:CheckRemoveOverlayCard(tp,1,REASON_EFFECT)
			-- 询问自己是否再取除1个超量素材并破坏场上的卡
			and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then  --"是否再取除超量素材并破坏场上的卡？"
			-- 中断当前效果处理（使无效发动与后续取除素材视为不同时发生）
			Duel.BreakEffect()
			if c:RemoveOverlayCard(tp,1,1,REASON_EFFECT)~=0 then
				-- 从双方场上选择1张卡作为要破坏的卡
				local g=Duel.SelectMatchingCard(tp,Card.IsOnField,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
				if #g>0 then
					-- 中断当前效果处理（使取除素材与破坏卡片视为不同时发生）
					Duel.BreakEffect()
					-- 为选中的卡显示广义的选择提示动画
					Duel.HintSelection(g)
					-- [脚本缺陷/YGO402] e1（①效果）的 Operation 调用了 Duel.Destroy 破坏场上1张卡，但第 14 行 e1:SetCategory 仅声明了 CATEGORY_NEGATE，未包含 CATEGORY_DESTROY（distg 也未标注可能破坏）。实际影响：依赖 CATEGORY_DESTROY 判定是否包含破坏效果的卡无法正确识别此效果。正确思路：在 e1:SetCategory 中补充 CATEGORY_DESTROY。
					Duel.Destroy(g,REASON_EFFECT)
				end
			end
		end
	end
end
-- ②效果发动条件：这张卡持有超量素材且这张卡是本次战斗的攻击怪兽
function s.descon1(e)
	local c=e:GetHandler()
	-- 检查这张卡的超量素材数量是否大于0，且当前攻击者为这张卡
	return c:GetOverlayCount()>0 and Duel.GetAttacker()==c
end
-- ②③效果共用的发动检查与操作信息设置：确认场上存在卡片并设置破坏操作信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取双方场上的全部卡片
	local g=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
	if chk==0 then return #g>0 end
	-- 设置当前连锁破坏场上1张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ②③效果共用的效果处理：从双方场上选择1张卡，显示选择提示动画并将其破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从双方场上的全部卡片中选择1张卡
	local g=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD):Select(tp,1,1,nil)
	if #g>0 then
		-- 为选中的卡显示广义的选择提示动画
		Duel.HintSelection(g)
		-- 以效果破坏选中的1张卡
		Duel.Destroy(g,REASON_EFFECT)
	end
end
-- ③效果发动条件：被破坏的这张卡原本在怪兽区域且是以超量召唤的方式出场的
function s.descon2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsSummonType(SUMMON_TYPE_XYZ)
end
