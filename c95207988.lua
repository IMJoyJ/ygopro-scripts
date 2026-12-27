--地縛共振
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从额外卡组特殊召唤的场上的怪兽被效果破坏的场合，以那之内的1只为对象才能发动。双方受到那只怪兽的攻击力一半数值的伤害。
-- ②：从额外卡组特殊召唤的自己的暗属性同调怪兽被选择作为攻击对象时，以场上1张卡为对象才能发动。那张卡破坏。
function c95207988.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：从额外卡组特殊召唤的场上的怪兽被效果破坏的场合，以那之内的1只为对象才能发动。双方受到那只怪兽的攻击力一半数值的伤害。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(95207988,0))  --"双方受到伤害"
	e2:SetCategory(CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetRange(LOCATION_SZONE)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,95207988)
	e2:SetCondition(c95207988.damcon)
	e2:SetTarget(c95207988.damtg)
	e2:SetOperation(c95207988.damop)
	c:RegisterEffect(e2)
	-- ②：从额外卡组特殊召唤的自己的暗属性同调怪兽被选择作为攻击对象时，以场上1张卡为对象才能发动。那张卡破坏。【真实缺陷·YGO402/YGO301】e3存在三处明确缺陷：第26行SetCategory误写为CATEGORY_SPECIAL_SUMMON且缺少CATEGORY_DESTROY；第32行destg取对象但e3漏写SetProperty(EFFECT_FLAG_CARD_TARGET)。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(95207988,1))  --"选择卡破坏"
	-- 【真实缺陷·YGO402】此处错误地将e3的效果分类设为CATEGORY_SPECIAL_SUMMON（疑似复制模板残留），但e3实际上是破坏效果、完全不涉及特殊召唤；正确做法是改为e3:SetCategory(CATEGORY_DESTROY)。
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BE_BATTLE_TARGET)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,95207988+1)
	e3:SetCondition(c95207988.descon)
	-- 【真实缺陷·YGO301】目标函数c95207988.destg内部调用了Duel.IsExistingTarget和Duel.SelectTarget进行取对象，但e3未调用e3:SetProperty(EFFECT_FLAG_CARD_TARGET)，会导致引擎不将e3视为取对象效果（影响抗取对象及对象转移等裁定判定）；正确做法是补上e3:SetProperty(EFFECT_FLAG_CARD_TARGET)。
	e3:SetTarget(c95207988.destg)
	e3:SetOperation(c95207988.desop)
	c:RegisterEffect(e3)
end
-- 定义①效果的破坏怪兽过滤函数：筛选之前在自己怪兽区、从额外卡组特殊召唤、非衍生物且被效果破坏的怪兽。（注：卡文写的是「场上的怪兽」，但脚本额外限制了c:IsPreviousControler(tp)，只判定自己场上的怪兽，与卡文描述存在差异。）
function c95207988.cfilter(c,tp)
	return c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsSummonLocation(LOCATION_EXTRA)
		and not c:IsType(TYPE_TOKEN)
		and c:IsReason(REASON_EFFECT)
end
-- ①效果的发动条件：检查本次破坏事件组eg中是否存在至少1只满足cfilter条件的怪兽。
function c95207988.damcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c95207988.cfilter,1,nil,tp)
end
-- 定义①效果的取对象过滤函数：筛选能成为效果对象且攻击力不为0的怪兽。
function c95207988.tgfilter(c,e)
	return c:IsCanBeEffectTarget(e) and not c:IsAttack(0)
end
-- ①效果的发动时处理函数：从被破坏的怪兽中筛选合法对象，若数量大于1则提示玩家选择1只（否则直接确定），设为效果对象并登记双方受到伤害的操作信息。
function c95207988.damtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local mg=eg:Filter(c95207988.cfilter,nil,tp):Filter(c95207988.tgfilter,nil,e)
	if chkc then return mg:IsContains(chkc) end
	if chk==0 then return mg:GetCount()>0 end
	local g=mg
	if mg:GetCount()>1 then
		-- 向发动玩家发送选择提示信息：“请选择效果的对象”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
		g=mg:Select(tp,1,1,nil)
	end
	-- 将选定的怪兽设为当前连锁的效果对象。
	Duel.SetTargetCard(g)
	-- 向连锁登记操作信息：预计对双方玩家（PLAYER_ALL）造成效果伤害。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,PLAYER_ALL,0)
end
-- ①效果的处理函数：若对象怪兽仍与当前效果相关联，则同时给与双方玩家相当于其攻击力一半数值的效果伤害并完成伤害结算。
function c95207988.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取①效果在发动时所选取的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 对发动者（tp）造成相当于对象怪兽攻击力一半数值的效果伤害（分步结算is_step=true）。
		Duel.Damage(tp,tc:GetAttack()/2,REASON_EFFECT,true)
		-- 对对方（1-tp）造成相当于对象怪兽攻击力一半数值的效果伤害（分步结算is_step=true）。
		Duel.Damage(1-tp,tc:GetAttack()/2,REASON_EFFECT,true)
		-- 配合前面分步伤害操作，统一触发伤害结算后的相关时点。
		Duel.RDComplete()
	end
end
-- ②效果的发动条件：检查被选为攻击对象的怪兽是否为自己场上表侧表示、暗属性、同调且从额外卡组特殊召唤的怪兽。
function c95207988.descon(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	return tc:IsControler(tp) and tc:IsFaceup() and tc:IsAttribute(ATTRIBUTE_DARK)
		and tc:IsType(TYPE_SYNCHRO) and tc:IsSummonLocation(LOCATION_EXTRA)
end
-- ②效果的发动时处理函数：检查场上是否存在可取对象的卡，提示玩家选择场上1张卡作为对象并登记破坏操作信息。
function c95207988.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	-- 发动前检查（chk==0）：判断双方场上是否存在至少1张可成为效果对象的卡。
	if chk==0 then return Duel.IsExistingTarget(nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向发动玩家发送选择提示信息：“请选择要破坏的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从双方场上选择1张卡作为效果对象。
	local g=Duel.SelectTarget(tp,nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 向连锁登记操作信息：预计破坏所选定的1张对象卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ②效果的处理函数：若对象卡仍与当前效果相关联，则将其以效果破坏。
function c95207988.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果在发动时所选取的对象卡。
	local tc=Duel.GetFirstTarget()
	-- 若对象卡仍与当前效果相关联，则以效果破坏该卡。【真实缺陷·YGO402】e3实际执行Duel.Destroy(tc,REASON_EFFECT)，但第26行的e3:SetCategory误写为CATEGORY_SPECIAL_SUMMON且未包含CATEGORY_DESTROY，会影响星尘龙等破坏对策卡的发动判定；应改为e3:SetCategory(CATEGORY_DESTROY)。
	if tc:IsRelateToEffect(e) then Duel.Destroy(tc,REASON_EFFECT) end
end
