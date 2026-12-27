--陰の光
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次，这些效果发动的回合，自己不能进行战斗阶段。
-- ①：以自己场上1只暗属性怪兽为对象才能发动。原本的种族·等级和那只怪兽相同的1只光属性怪兽从卡组·额外卡组特殊召唤。
-- ②：把墓地的这张卡除外才能发动。这个回合自己在通常召唤外加上只有1次，自己主要阶段可以把1只光·暗属性怪兽召唤。
function c61322713.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：以自己场上1只暗属性怪兽为对象才能发动。原本的种族·等级和那只怪兽相同的1只光属性怪兽从卡组·额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(61322713,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,61322713)
	e1:SetCost(c61322713.cost1)
	e1:SetTarget(c61322713.target)
	e1:SetOperation(c61322713.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：把墓地的这张卡除外才能发动。这个回合自己在通常召唤外加上只有1次，自己主要阶段可以把1只光·暗属性怪兽召唤。（注：cost2中IsAbleToRemove应改为IsAbleToRemoveAsCost，详见第71行）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(61322713,1))  --"追加召唤"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,61322714)
	e2:SetCost(c61322713.cost2)
	e2:SetTarget(c61322713.sumtg)
	e2:SetOperation(c61322713.sumop)
	c:RegisterEffect(e2)
end
-- 效果①的Cost回调（同时被cost2复用）：检查本回合未进入过战斗阶段，并附加本回合不能进行战斗阶段的誓约限制
function c61322713.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己本回合进入战斗阶段的次数是否为0（已进入过战斗阶段则不能发动）
	if chk==0 then return Duel.GetActivityCount(tp,ACTIVITY_BATTLE_PHASE)==0 end
	-- 这些效果发动的回合，自己不能进行战斗阶段。（注册覆盖至回合结束的EFFECT_CANNOT_BP誓约效果）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_BP)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetTargetRange(1,0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向自己（tp）注册本回合不能进入战斗阶段的誓约效果
	Duel.RegisterEffect(e1,tp)
end
-- 定义过滤函数filter，筛选自己场上表侧表示、暗属性、原本等级大于0且卡组/额外卡组存在对应可特召光属性怪兽的怪兽
function c61322713.filter(c,e,tp)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_DARK)
		and c:GetOriginalLevel()>0
		-- 检查卡组或额外卡组中是否存在满足spfilter条件的对应光属性怪兽
		and Duel.IsExistingMatchingCard(c61322713.spfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil,e,tp,c)
end
-- 定义过滤函数spfilter，筛选原本种族和原本等级均与对象相同、可特殊召唤且对应区域有空格的光属性怪兽
function c61322713.spfilter(c,e,tp,tc)
	-- 若候选怪兽在卡组，则检查自己主要怪兽区域是否有可用空格
	local b1=c:IsLocation(LOCATION_DECK) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
	-- 若候选怪兽在额外卡组，则检查自己场上是否有可用于该怪兽从额外卡组特殊召唤的空格
	local b2=c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
	return c:IsAttribute(ATTRIBUTE_LIGHT)
		and c:GetOriginalRace()==tc:GetOriginalRace()
		and c:GetOriginalLevel()==tc:GetOriginalLevel()
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and (b1 or b2)
end
-- 效果①的Target回调：处理对象转移校验、发动可行性检查、选择1只对象暗属性怪兽并声明特召操作信息
function c61322713.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c61322713.filter(chkc,e,tp) end
	-- 发动时检查自己怪兽区域是否存在至少1只满足filter条件且可成为效果对象的暗属性怪兽
	if chk==0 then return Duel.IsExistingTarget(c61322713.filter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 向发动玩家显示「请选择效果的对象」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让发动玩家从自己怪兽区域选择1只满足filter条件的暗属性怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c61322713.filter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	-- 设置当前连锁从卡组·额外卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_EXTRA)
end
-- 效果①的Operation回调：在对象仍与效果关联且为表侧表示时，从卡组·额外卡组选1只原本种族·等级相同的光属性怪兽特殊召唤
function c61322713.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本连锁中指定的第一个对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 向发动玩家显示「请选择要特殊召唤的卡」的选择提示
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让发动玩家从自己卡组或额外卡组选择1只满足spfilter条件的光属性怪兽
		local g=Duel.SelectMatchingCard(tp,c61322713.spfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil,e,tp,tc)
		if g:GetCount()>0 then
			-- 将选中的光属性怪兽表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- 效果②的Cost回调：检查未进过战斗阶段与除外自身代价，将墓地的本卡除外并施加不能进行战斗阶段的誓约限制（注：第71行谓词错误）
function c61322713.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 【缺陷 YGO352】此处校验墓地的本卡能否作为代价除外，却使用了非代价谓词c:IsAbleToRemove()，而下一行以REASON_COST执行Duel.Remove。应改用c:IsAbleToRemoveAsCost()以保持代价除外判定口径一致（特定限制效果下两者判定不同）
	if chk==0 then return c61322713.cost1(e,tp,eg,ep,ev,re,r,rp,0) and c:IsAbleToRemove() end
	-- 将墓地的本卡表侧表示除外以支付发动代价
	Duel.Remove(c,POS_FACEUP,REASON_COST)
	c61322713.cost1(e,tp,eg,ep,ev,re,r,rp,1)
end
-- 效果②的Target回调：检查玩家可进行召唤与追加召唤，且本回合未适用过同名卡的追加召唤标识
function c61322713.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己本回合是否可以进行通常召唤以及是否还能获得额外的追加召唤次数
	if chk==0 then return Duel.IsPlayerCanSummon(tp) and Duel.IsPlayerCanAdditionalSummon(tp)
		-- 检查自己本回合是否尚未获得过「阴之光」的追加召唤标识
		and Duel.GetFlagEffect(tp,61322713)==0 end
end
-- 效果②的Operation回调：若本回合尚未适用过同名卡追加召唤效果，则注册本回合可追加召唤1只光·暗属性怪兽的持续效果及标识
function c61322713.sumop(e,tp,eg,ep,ev,re,r,rp)
	-- 若本回合已经登记过「阴之光」的追加召唤标识则直接返回，避免重复叠加
	if Duel.GetFlagEffect(tp,61322713)~=0 then return end
	-- 这个回合自己在通常召唤外加上只有1次，自己主要阶段可以把1只光·暗属性怪兽召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(61322713,2))  --"使用「阴之光」的效果召唤"
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_EXTRA_SUMMON_COUNT)
	e1:SetTargetRange(LOCATION_HAND+LOCATION_MZONE,0)
	-- 限定此次追加召唤的适用对象为光属性或暗属性怪兽
	e1:SetTarget(aux.TargetBoolFunction(Card.IsAttribute,ATTRIBUTE_LIGHT+ATTRIBUTE_DARK))
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向自己（tp）注册本回合有效的追加召唤次数效果EFFECT_EXTRA_SUMMON_COUNT
	Duel.RegisterEffect(e1,tp)
	-- 为自己（tp）注册持续至回合结束的标识，防止本回合重复适用「阴之光」的追加召唤效果
	Duel.RegisterFlagEffect(tp,61322713,RESET_PHASE+PHASE_END,0,1)
end
