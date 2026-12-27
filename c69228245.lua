--EMチェーンジラフ
-- 效果：
-- ←5 【灵摆】 5→
-- ①：自己怪兽1只被战斗破坏时才能发动。这张卡破坏，那只战斗破坏的怪兽攻击表示特殊召唤。这个效果特殊召唤的怪兽在这个回合不会被战斗破坏。
-- 【怪兽效果】
-- ①：这张卡召唤·特殊召唤成功时，以对方场上1只表侧表示怪兽为对象才能发动。这只怪兽表侧表示存在期间，作为对象的表侧表示怪兽不能攻击，效果无效化。
function c69228245.initial_effect(c)
	-- 为这张灵摆怪兽添加灵摆属性（灵摆召唤与灵摆卡发动）
	aux.EnablePendulumAttribute(c)
	-- ①：自己怪兽1只被战斗破坏时才能发动。这张卡破坏，那只战斗破坏的怪兽攻击表示特殊召唤。这个效果特殊召唤的怪兽在这个回合不会被战斗破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(69228245,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCode(EVENT_BATTLE_DESTROYED)
	e1:SetCondition(c69228245.spcon)
	e1:SetTarget(c69228245.sptg)
	e1:SetOperation(c69228245.spop)
	c:RegisterEffect(e1)
	-- ①：这张卡召唤·特殊召唤成功时，以对方场上1只表侧表示怪兽为对象才能发动。这只怪兽表侧表示存在期间，作为对象的表侧表示怪兽不能攻击，效果无效化。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(69228245,1))
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetTarget(c69228245.target)
	e2:SetOperation(c69228245.operation)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
end
-- 定义过滤函数：检查卡片之前是否位于自己怪兽区
function c69228245.cfilter(c,tp)
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(tp)
end
-- 定义灵摆①效果的发动条件函数：仅当同时被战斗破坏的怪兽刚好为1只且该怪兽原本在自己怪兽区时返回true
function c69228245.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:GetCount()==1 and eg:IsExists(c69228245.cfilter,1,nil,tp)
end
-- 定义灵摆①效果的目标函数：检查这张卡能否被破坏、自己怪兽区是否有空位且那只被战破的怪兽能否以表侧攻击表示特殊召唤
function c69228245.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=eg:GetFirst()
	if chk==0 then return e:GetHandler():IsDestructable()
		-- 检查自己怪兽区是否有至少1个可用空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and tc and tc:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK) end
	-- 设置CATEGORY_DESTROY操作信息，登记将要破坏这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
	-- 设置CATEGORY_SPECIAL_SUMMON操作信息，登记将要特殊召唤那只被战破的怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,tc,1,0,0)
end
-- 定义灵摆①效果的处理函数：若这张卡仍与效果关联则破坏自身，随后在自己怪兽区有空位时将被战破怪兽攻击表示特殊召唤并赋予本回合不会被战斗破坏的效果
function c69228245.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=eg:GetFirst()
	if c:IsRelateToEffect(e)
		-- 破坏灵摆区的这张卡并确认破坏成功（真实脚本缺陷YGO402：e1:SetCategory仅设置了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_DESTROY，尽管sptg登记了CATEGORY_DESTROY操作信息且此处实际执行了破坏，会导致依赖SetCategory检测破坏效果的卡片无法正确识别）
		and Duel.Destroy(c,REASON_EFFECT)~=0
		-- 再次确认自己怪兽区仍有至少1个可用空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 将被战斗破坏的那只怪兽以表侧攻击表示特殊召唤到自己场上并确认成功
		and tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_ATTACK)~=0 then
		-- 这个效果特殊召唤的怪兽在这个回合不会被战斗破坏。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(1)
		tc:RegisterEffect(e1)
	end
end
-- 定义怪兽①效果的目标函数：以对方场上1只表侧表示怪兽为对象，登记CATEGORY_DISABLE操作信息
function c69228245.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and chkc:IsFaceup() end
	-- 发动条件检查：对方怪兽区须存在至少1只表侧表示怪兽可供取对象
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己发送选择表侧表示卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从对方怪兽区选择1只表侧表示怪兽作为效果对象
	local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置CATEGORY_DISABLE操作信息，登记被选中的对象怪兽g
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- 定义怪兽①效果的处理函数：在这张卡与对象怪兽均保持关联且对象为表侧表示、不受此效果免疫时建立持续对象关系，施加效果无效和不能攻击
function c69228245.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsRelateToEffect(e)
		and not tc:IsImmuneToEffect(e) then
		c:SetCardTarget(tc)
		-- 这只怪兽表侧表示存在期间，作为对象的表侧表示怪兽效果无效化（依赖rcon持续校验对象关联关系）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetCondition(c69228245.rcon)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_CANNOT_ATTACK)
		tc:RegisterEffect(e2)
	end
end
-- 定义持续有效条件函数：仅当发动此效果的卡（e:GetOwner()）仍与对象怪兽保持CardTarget关联时返回true
function c69228245.rcon(e)
	return e:GetOwner():IsHasCardTarget(e:GetHandler())
end
