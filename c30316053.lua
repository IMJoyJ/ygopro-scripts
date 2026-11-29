--災禍の根絶者
local s,id,o=GetID()
-- 卡片初始化函数，注册①手卡无效特殊召唤并破坏再特殊召唤自身效果、②送墓使场上怪兽攻击力减半效果，以及③自己无怪兽时手卡发动效果抗无效的永续效果
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：对方的场上·墓地·除外状态（表侧）的不能通常召唤的怪兽是4只以上，对方把1只怪兽特殊召唤之际才能发动。那次特殊召唤无效，那只怪兽破坏。那之后，这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DISABLE_SUMMON+CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EVENT_SPSUMMON)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.dscon)
	e1:SetTarget(s.dstg)
	e1:SetOperation(s.dsop)
	c:RegisterEffect(e1)
	-- ②：把场上的这张卡送去墓地才能发动。选场上1只表侧表示怪兽，那个攻击力变成一半。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.atkcost)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
	-- 自己场上没有怪兽存在的场合，在手卡发动的这张卡的效果的发动和效果不会被无效化。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_INACTIVATE)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e3:SetValue(s.efilter)
	-- 全局注册自身效果的发动不会被无效的效果
	Duel.RegisterEffect(e3,0)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_CANNOT_DISEFFECT)
	-- 全局注册自身发动的效果不会被无效的效果
	Duel.RegisterEffect(e4,0)
end
-- 过滤不能通常召唤的怪兽：表侧表示（除外区亦需表侧）且不可通常召唤的怪兽卡
function s.nsfilter(c)
	return c:IsFaceupEx() and not c:IsSummonableCard() and c:IsType(TYPE_MONSTER)
end
-- ①效果的发动条件函数：对方仅特殊召唤1只怪兽之际（无连锁），且对方场上·墓地·表侧除外区存在4只以上不能通常召唤的怪兽
function s.dscon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查是否为对方准备特殊召唤且当前处于召唤窗口并且仅有1只怪兽被特殊召唤
	return tp~=ep and Duel.GetCurrentChain()==0 and eg:GetCount()==1
		-- 检查对方的怪兽区、墓地以及表侧除外区中是否存在至少4只不能通常召唤的怪兽
		and Duel.IsExistingMatchingCard(s.nsfilter,tp,0,LOCATION_MZONE+LOCATION_GRAVE+LOCATION_REMOVED,4,nil)
end
-- ①效果的目标函数：检查自己怪兽区空位与手卡这张卡是否可特殊召唤
function s.dstg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动检查：确认自己怪兽区至少有1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记使正在特殊召唤的怪兽召唤无效的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DISABLE_SUMMON,eg,eg:GetCount(),0,0)
	-- 登记破坏正在特殊召唤的怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,eg:GetCount(),0,0)
	-- 登记从手卡特殊召唤这张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：使对方的特殊召唤无效并破坏该怪兽，若破坏成功且自身仍在连锁中则将自身从手卡特殊召唤
function s.dsop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 使正在特殊召唤的怪兽群eg的特殊召唤无效
	Duel.NegateSummon(eg)
	-- 以效果破坏被无效召唤的怪兽并判断是否破坏成功
	if Duel.Destroy(eg,REASON_EFFECT)~=0
		and c:IsRelateToChain() then
		-- 将手卡的这张卡以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果的代价函数：检查并把场上的这张卡送去墓地作为代价
function s.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 把这张卡以代价形式送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- ②效果的目标函数：检查场上是否存在除自身以外的表侧表示怪兽
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认双方怪兽区存在至少1只除这张卡以外的表侧表示怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler()) end
end
-- ②效果的处理函数：选场上1只表侧表示怪兽，使其攻击力变为当前值的一半（向上取整）
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家发送选择表侧表示怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从双方怪兽区选择1只表侧表示的怪兽
	local g=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		-- 为选中的怪兽播放广义取对象提示动画
		Duel.HintSelection(g)
		-- 选的怪兽的攻击力变成一半。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(math.ceil(tc:GetAttack()/2))
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
-- 抗无效判定函数：当自身效果在手卡发动且发动时自己场上没有怪兽存在时，免疫发动无效和效果无效
function s.efilter(e,ct)
	-- 从指定连锁ct中提取触发的效果、发动玩家及发动位置信息
	local te,tp,loc=Duel.GetChainInfo(ct,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_PLAYER,CHAININFO_TRIGGERING_LOCATION)
	if not te then return false end
	if te:GetOwner()~=e:GetOwner() then return false end
	-- 判断触发位置是否为手卡且发动玩家当时的怪兽区没有怪兽
	return loc==LOCATION_HAND and Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0
end
