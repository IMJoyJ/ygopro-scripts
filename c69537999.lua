--ブレイズ・キャノン
-- 效果：
-- ①：以对方场上1只怪兽为对象才能把这个效果发动（这个效果发动的回合，自己怪兽不能攻击）。从手卡把1只攻击力500以下的炎族怪兽送去墓地，作为对象的对方怪兽破坏。
function c69537999.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：以对方场上1只怪兽为对象才能把这个效果发动（这个效果发动的回合，自己怪兽不能攻击）。从手卡把1只攻击力500以下的炎族怪兽送去墓地，作为对象的对方怪兽破坏。（真实缺陷 YGO402：e2 的 SetCategory 只写了 CATEGORY_DESTROY，漏写了 CATEGORY_TOGRAVE，尽管 desop 必然将手卡送去墓地且 destg 已设置了 CATEGORY_TOGRAVE；这会导致检测 CATEGORY_TOGRAVE 的效果无法识别此效果。应改为 CATEGORY_DESTROY+CATEGORY_TOGRAVE）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(69537999,0))  --"对方场上存在的1只怪兽破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCost(c69537999.descost)
	e2:SetTarget(c69537999.destg)
	e2:SetOperation(c69537999.desop)
	c:RegisterEffect(e2)
end
-- 效果①的发动代价：检查本回合自己是否未进行过攻击，并施加直到回合结束时自己怪兽不能攻击的誓约限制
function c69537999.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：要求自己本回合尚未声明过攻击（ACTIVITY_ATTACK 次数为 0）
	if chk==0 then return Duel.GetActivityCount(tp,ACTIVITY_ATTACK)==0 end
	-- （这个效果发动的回合，自己怪兽不能攻击）。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ATTACK)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_OATH)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将“自己怪兽不能攻击直到回合结束”的誓约效果注册到自己玩家上
	Duel.RegisterEffect(e1,tp)
end
-- 过滤手卡中攻击力500以下的炎族怪兽
function c69537999.disfilter(c)
	return c:IsAttackBelow(500) and c:IsRace(RACE_PYRO)
end
-- 效果①的目标检测与取对象函数：校验手卡存在可送墓的炎族怪兽且对方场上有可成为对象的怪兽，并选择1只对方怪兽作为对象
function c69537999.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) end
	-- 检查自己手卡中是否存在至少1只攻击力500以下的炎族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c69537999.disfilter,tp,LOCATION_HAND,0,1,nil)
		-- 检查对方场上是否存在至少1只可成为效果对象的怪兽
		and Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己提示“请选择要破坏的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让自己在对方场上选择1只怪兽作为本效果的对象
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_MZONE,1,1,nil)
	-- 登记连锁操作信息：预计破坏所选的对方怪兽 g
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 登记连锁操作信息：预计从自己手卡把1张卡送去墓地（与 e2:SetCategory 漏写 CATEGORY_TOGRAVE 构成不一致，见 YGO402）
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND)
end
-- 效果①的结算函数：先从手卡把1只攻击力500以下的炎族怪兽送去墓地，确认其进入墓地后再破坏对象对方怪兽
function c69537999.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己提示“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让自己在手卡中选择1只攻击力500以下的炎族怪兽
	local g=Duel.SelectMatchingCard(tp,c69537999.disfilter,tp,LOCATION_HAND,0,1,1,nil)
	local gc=g:GetFirst()
	-- 【真实脚本缺陷 YGO402】此处调用 Duel.SendtoGrave 将手卡怪兽送去墓地并确认其位于墓地，但效果 e2 的 SetCategory 未包含 CATEGORY_TOGRAVE（仅写了 CATEGORY_DESTROY，与 destg 第 41 行的 SetOperationInfo 也不一致）。影响：判定 re:IsHasCategory(CATEGORY_TOGRAVE) 的效果无法识别该效果会送墓。修复：将第 12 行改为 e2:SetCategory(CATEGORY_DESTROY+CATEGORY_TOGRAVE)。
	if g:GetCount()>0 and Duel.SendtoGrave(g,REASON_EFFECT)>0 and gc:IsLocation(LOCATION_GRAVE) then
		-- 获取发动时指定的对方怪兽对象
		local tc=Duel.GetFirstTarget()
		if tc and tc:IsRelateToEffect(e) and tc:IsControler(1-tp) then
			-- 以效果破坏原因破坏该对象怪兽
			Duel.Destroy(tc,REASON_EFFECT)
		end
	end
end
