--古代の機械戦車兵
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤的场合才能发动。从手卡把「古代的机械战车兵」以外的1只「古代的机械」怪兽无视召唤条件特殊召唤。对方场上有怪兽存在的场合，也能作为代替从自己墓地选。
-- ②：以自己场上1张表侧表示卡为对象才能发动。那张卡破坏。这个回合中自己场上的「古代的机械巨人」以及有那个卡名记述的怪兽的攻击力上升600。
function c91098230.initial_effect(c)
	-- 声明本卡效果文本中记述了卡名「古代的机械巨人」(83104731)，供其他效果进行卡名记述检索与判定。
	aux.AddCodeList(c,83104731)
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡召唤·特殊召唤的场合才能发动。从手卡把「古代的机械战车兵」以外的1只「古代的机械」怪兽无视召唤条件特殊召唤。对方场上有怪兽存在的场合，也能作为代替从自己墓地选。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(91098230,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,91098230)
	e1:SetTarget(c91098230.sptg)
	e1:SetOperation(c91098230.spop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- 这个卡名的①②的效果1回合各能使用1次。②：以自己场上1张表侧表示卡为对象才能发动。那张卡破坏。这个回合中自己场上的「古代的机械巨人」以及有那个卡名记述的怪兽的攻击力上升600。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(91098230,1))  --"破坏"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1,91098231)
	e3:SetTarget(c91098230.destg)
	e3:SetOperation(c91098230.desop)
	c:RegisterEffect(e3)
end
-- 定义效果①的候选怪兽过滤函数：排除同名卡「古代的机械战车兵」，要求是「古代的机械」字段怪兽、可无视召唤条件特殊召唤，且位于手卡或（对方场上有怪兽存在时）位于墓地。
function c91098230.filter1(c,e,tp)
	return not c:IsCode(91098230) and c:IsSetCard(0x7) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
		-- 限定候选卡必须在自己手卡；若位于自己墓地，则仅在对方怪兽区域存在至少1只怪兽时才符合条件。
		and (c:IsLocation(LOCATION_HAND) or c:IsLocation(LOCATION_GRAVE) and Duel.IsExistingMatchingCard(nil,tp,0,LOCATION_MZONE,1,nil))
end
-- 效果①的Target函数：chk==0时检查自己怪兽区域有空位且手卡或符合条件的墓地存在可特殊召唤的「古代的机械」怪兽，并登记特殊召唤操作信息。
function c91098230.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在chk==0时确认tp的怪兽区域至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 在chk==0时检查tp手卡或墓地中是否存在至少1只满足filter1的怪兽。
		and Duel.IsExistingMatchingCard(c91098230.filter1,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 登记当前连锁的特殊召唤操作信息，标明预计从tp手卡或墓地特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
-- 效果①的Operation函数：确认仍有怪兽区空位后，提示玩家从手卡或墓地（经过王家长眠之谷过滤）选择1只满足条件的「古代的机械」怪兽，无视召唤条件表侧表示特殊召唤。
function c91098230.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时若tp的怪兽区域已没有空位则直接终止效果处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向操作玩家tp发送提示消息，提示其选择要特殊召唤的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家tp从手卡或墓地选择1只满足filter1且不受王家长眠之谷影响的怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c91098230.filter1),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽无视召唤条件（ignore_cond=true）以表侧表示特殊召唤到tp场上。
		Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP)
	end
end
-- 效果②（destg）的Target函数：选择自己场上1张表侧表示卡作为破坏对象并登记破坏操作信息。注：第50行if chkc分支漏写了chkc:IsControler(tp)校验。
function c91098230.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【缺陷/YGO304】对象转移校验分支漏写了chkc:IsControler(tp)限定，仅检查chkc:IsOnField() and chkc:IsFaceup()，与卡文「以自己场上1张表侧表示卡为对象」及同函数第51、53行Duel.IsExistingTarget/SelectTarget仅限自己场上(LOCATION_ONFIELD,0)的写法矛盾；影响：遇到转移效果对象的连锁效果时，可能错误地允许将对象转移到对方场上的表侧表示卡；正确写法：if chkc then return chkc:IsOnField() and chkc:IsControler(tp) and chkc:IsFaceup() end。
	if chkc then return chkc:IsOnField() and chkc:IsFaceup() end
	-- 在chk==0时检查自己场上是否存在至少1张表侧表示且可成为对象的卡。
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_ONFIELD,0,1,nil) end
	-- 向操作玩家tp发送提示消息，提示其选择要破坏的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家tp从自己场上选择1张表侧表示的卡作为本效果的对象。
	local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_ONFIELD,0,1,1,nil)
	-- 登记当前连锁的破坏操作信息，标明破坏对象为所选的1张卡g。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 效果②（desop）的Operation函数：若对象仍与效果关联则将其破坏，随后给tp注册持续到回合结束的全场效果，使自己场上「古代的机械巨人」及有其卡名记述的怪兽攻击力上升600。
function c91098230.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的唯一对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因将对象卡tc破坏。
		Duel.Destroy(tc,REASON_EFFECT)
	end
	-- 这个回合中自己场上的「古代的机械巨人」以及有那个卡名记述的怪兽的攻击力上升600。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(c91098230.atktg)
	e1:SetValue(600)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将持续至结束阶段的攻击力上升600的场地效果注册给玩家tp。
	Duel.RegisterEffect(e1,tp)
end
-- 定义攻击力上升效果的作用对象过滤函数：卡名为「古代的机械巨人」(83104731)或效果文本记述了该卡名的怪兽。
function c91098230.atktg(e,c)
	-- 判定怪兽c是否为「古代的机械巨人」(83104731)或记述了该卡名。
	return c:IsCode(83104731) or aux.IsCodeListed(c,83104731)
end
