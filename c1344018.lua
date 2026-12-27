--時空のペンデュラムグラフ
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：只要这张卡在魔法与陷阱区域存在，对方不能把自己场上的魔法师族怪兽作为陷阱卡的效果的对象。
-- ②：以自己的怪兽区域·灵摆区域1张「魔术师」灵摆怪兽卡和对方场上1张卡为对象才能发动。那些卡破坏。没能因这个效果把2张卡破坏的场合，可以把场上1张卡送去墓地。
function c1344018.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	c:RegisterEffect(e1)
	-- ①：只要这张卡在魔法与陷阱区域存在，对方不能把自己场上的魔法师族怪兽作为陷阱卡的效果的对象。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	-- 设置受保护的目标条件为种族是魔法师族（RACE_SPELLCASTER）的怪兽
	e2:SetTarget(aux.TargetBoolFunction(Card.IsRace,RACE_SPELLCASTER))
	e2:SetValue(c1344018.evalue)
	c:RegisterEffect(e2)
	-- ②：以自己的怪兽区域·灵摆区域1张「魔术师」灵摆怪兽卡和对方场上1张卡为对象才能发动。那些卡破坏。没能因这个效果把2张卡破坏的场合，可以把场上1张卡送去墓地。（这个卡名的②的效果1回合只能使用1次。）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(1344018,0))  --"卡片破坏"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_SZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetCountLimit(1,1344018)
	e3:SetTarget(c1344018.destg)
	e3:SetOperation(c1344018.desop)
	c:RegisterEffect(e3)
end
-- 定义evalue限制函数：仅当发动的效果re属于陷阱卡（TYPE_TRAP）且由对方（rp==1-e:GetHandlerPlayer()）发动时，禁止成为对象
function c1344018.evalue(e,re,rp)
	return re:IsActiveType(TYPE_TRAP) and rp==1-e:GetHandlerPlayer()
end
-- 定义desfilter过滤器：筛选表侧表示、属于「魔术师」（0x98）字段且类型为灵摆卡（TYPE_PENDULUM）的卡
function c1344018.desfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x98) and c:IsType(TYPE_PENDULUM)
end
-- 定义destg目标函数：检查自己怪兽区·灵摆区是否存在符合desfilter条件的「魔术师」灵摆怪兽卡，以及对方场上是否存在任意可取对象的卡
function c1344018.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 发动检查：确认自己怪兽区或灵摆区存在至少1张可作为对象的表侧表示「魔术师」灵摆怪兽卡
	if chk==0 then return Duel.IsExistingTarget(c1344018.desfilter,tp,LOCATION_MZONE+LOCATION_PZONE,0,1,nil)
		-- 发动检查：确认对方场上（LOCATION_ONFIELD）存在至少1张可作为对象的卡
		and Duel.IsExistingTarget(nil,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向玩家tp发送选择提示“请选择要破坏的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家tp从自己怪兽区或灵摆区选择1张表侧表示的「魔术师」灵摆怪兽卡作为对象并存入g1
	local g1=Duel.SelectTarget(tp,c1344018.desfilter,tp,LOCATION_MZONE+LOCATION_PZONE,0,1,1,nil)
	-- 向玩家tp发送选择提示“请选择要破坏的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家tp从对方场上选择1张卡作为对象并存入g2
	local g2=Duel.SelectTarget(tp,nil,tp,0,LOCATION_ONFIELD,1,1,nil)
	g1:Merge(g2)
	-- 设置本次连锁的操作信息为破坏合并后的2张对象卡g1（CATEGORY_DESTROY）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g1,2,0,0)
end
-- 定义desop效果处理函数：先破坏仍与本效果关联的对象卡；若实际破坏数量不等于2，则可选择场上1张卡送去墓地
function c1344018.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 取得发动时选取的全部对象卡并过滤出仍与本效果关联（未离场等）的卡片组g
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 破坏卡片组g，若实际被破坏的数量不等于2（如对象离场、免疫或被代破）则进入后续条件分支
	if Duel.Destroy(g,REASON_EFFECT)~=2 then
		-- 取得双方场上（LOCATION_ONFIELD）的所有卡片组g2
		local g2=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
		-- 若场上仍有卡，询问玩家tp是否要选场上1张卡送去墓地（aux.Stringid(1344018,1)）
		if g2:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(1344018,1)) then  --"是否选场上1张卡送去墓地？"
			-- 插入效果中断Duel.BreakEffect()，使破坏处理与后续送去墓地处理视为不同时处理
			Duel.BreakEffect()
			-- 向玩家tp发送选择提示“请选择要送去墓地的卡”
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
			local sg=g2:Select(tp,1,1,nil)
			-- 对选中的卡sg显示选择提示动画（不取对象）
			Duel.HintSelection(sg)
			-- 将选中的卡sg以效果原因送去墓地；【YGO402 核查】e3:SetCategory仅声明了CATEGORY_DESTROY而未包含CATEGORY_TOGRAVE。按OCG规则，送墓属于未能破坏2张卡时才可执行的条件分支（发动时不确定，故destg不设CATEGORY_TOGRAVE操作信息），但若存在通过IsHasCategory(CATEGORY_TOGRAVE)判断的效果，此处存在漏标风险
			Duel.SendtoGrave(sg,REASON_EFFECT)
		end
	end
end
