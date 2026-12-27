--傀儡遊儀－サービスト・パペット
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以最多有自己场上的「机关傀儡」超量怪兽数量的对方场上的怪兽为对象才能发动。那些怪兽的控制权直到结束阶段得到。
-- ②：自己场上有「机关傀儡」超量怪兽存在的场合，把这个回合没有送去墓地的这张卡从墓地除外，以自己或对方的墓地1只超量怪兽为对象才能发动。那只怪兽在自己或对方的场上守备表示特殊召唤。
local s,id,o=GetID()
-- 注册卡片「傀儡游仪-服务傀儡」的①（发动取得控制权）与②（墓地除外特召超量怪兽）两个效果
function s.initial_effect(c)
	-- ①：以最多有自己场上的「机关傀儡」超量怪兽数量的对方场上的怪兽为对象才能发动。那些怪兽的控制权直到结束阶段得到。（这个卡名的①的效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"取得对方场上怪兽控制权"
	e1:SetCategory(CATEGORY_CONTROL)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：自己场上有「机关傀儡」超量怪兽存在的场合，把这个回合没有送去墓地的这张卡从墓地除外，以自己或对方的墓地1只超量怪兽为对象才能发动。那只怪兽在自己或对方的场上守备表示特殊召唤。（这个卡名的②的效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"在自己或对方场上特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon)
	-- 设置②效果的发动代价：把墓地的这张卡除外（aux.bfgcost）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 定义①效果统计用过滤条件filter：自己场上表侧表示的「机关傀儡」（0x1083）超量怪兽
function s.filter(c)
	return c:IsSetCard(0x1083) and c:IsType(TYPE_XYZ) and c:IsFaceup()
end
-- 定义①效果的对象检查与选择函数target：计算可夺取控制权的最大数量ct，选取1~ct只对方怪兽为对象并设置操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [真实缺陷/YGO117] 取自己场上「机关傀儡」超量怪兽数与自己可用怪兽区格数的最小值作为ct；但Duel.GetLocationCount(tp,LOCATION_MZONE)缺少第4参LOCATION_REASON_CONTROL（默认LOCATION_REASON_TOFIELD），按ocgcore/field.cpp:704-707与760-785会误受filter_must_use_mzone及EFFECT_MAX_MZONE错误reason影响导致空位判断错误，应改为Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_CONTROL)
	local ct=math.min(Duel.GetFieldGroup(tp,LOCATION_MZONE,0):FilterCount(s.filter,nil),Duel.GetLocationCount(tp,LOCATION_MZONE))
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and Card.IsControlerCanBeChanged(chkc) end
	-- 检查对方场上是否存在可转移控制权的怪兽且我方至少可夺取1只（ct>0）
	if chk==0 then return Duel.IsExistingTarget(Card.IsControlerCanBeChanged,tp,0,LOCATION_MZONE,1,nil) and ct>0 end
	-- 向自己玩家发送选择提示「请选择要改变控制权的怪兽」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 从对方怪兽区选择1至ct只可改变控制权的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,Card.IsControlerCanBeChanged,tp,0,LOCATION_MZONE,1,ct,nil)
	-- 设置操作信息：改变所选对象怪兽的控制权
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,g:GetCount(),0,0)
end
-- 定义①效果的处理函数activate：获取仍与本连锁有联系的对象怪兽并转移控制权直到结束阶段
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁中仍与效果保持联系的全部对象怪兽组tg
	local tg=Duel.GetTargetsRelateToChain()
	-- 将对象怪兽组tg的控制权转移给我方，持续至当前回合结束阶段
	Duel.GetControl(tg,tp,PHASE_END,1)
end
-- 定义②效果条件检查用过滤条件cfilter：表侧表示的「机关傀儡」（0x1083）超量怪兽
function s.cfilter(c)
	return c:IsSetCard(0x1083) and c:IsType(TYPE_XYZ) and c:IsFaceup()
end
-- 定义②效果的发动条件函数spcon：存在「机关傀儡」超量怪兽且非本回合送去墓地（注：隐藏优先级Bug——第52-53行A and B or C未加括号，IsReason(REASON_RETURN)为真时会绕过场上须有「机关傀儡」超量怪兽的条件）
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否存在表侧「机关傀儡」超量怪兽（注：受下句or优先级影响，IsReason(REASON_RETURN)时该检查会被绕过）
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil) and
	-- 判定这张卡不是在当前回合进入墓地或属于回到墓地的情况（真实脚本缺陷：缺少括号，and优先级高于or导致返回墓地时即使无「机关傀儡」超量怪兽也会返回true）
	Duel.GetTurnCount()~=e:GetHandler():GetTurnID() or e:GetHandler():IsReason(REASON_RETURN)
end
-- 定义②效果的目标过滤条件spfilter：超量怪兽且可被特殊召唤（存在第56行YGO311缺陷）
function s.spfilter(c,e,tp)
	-- [真实缺陷/YGO311] 关联效果spop仅以POS_FACEUP_DEFENSE守备表示特殊召唤，但IsCanBeSpecialSummoned省略了第6参sumpos（ocgcore/libcard.cpp:2394默认POS_FACEUP含攻击表示），在禁止守备表示特召的封锁效果下会误判可发动；且②效果可特召至自己或对方场上，应按toplayer为tp与1-tp分别配合可用格数校验POS_FACEUP_DEFENSE
	return c:IsType(TYPE_XYZ) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义②效果的对象检查与选择函数sptg：检查双方至少一侧怪兽区有空位且双方墓地存在可特召超量怪兽并取对象（另注隐藏缺陷：第59行chkc分支误写chkc:IsControler(tp)，漏掉了对方墓地的对象再判定）
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.spfilter(chkc,e,tp) end
	-- 检查自己或对方的怪兽区域是否至少有一侧有可用空位
	if chk==0 then return (Duel.GetLocationCount(tp,LOCATION_MZONE)>0 or Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0)
		-- 检查自己或对方墓地是否存在至少1只满足spfilter的超量怪兽可成为对象
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,e,tp) end
	-- 向自己玩家发送选择提示「请选择要特殊召唤的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己或对方墓地选择1只符合条件的超量怪兽作为效果对象
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil,e,tp)
	-- 设置操作信息：特殊召唤选中的超量怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 定义②效果的处理函数spop：分别检查能否以表侧守备表示特召到自己或对方场上，由玩家选择并执行特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的目标超量怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 检查能否将tc以表侧守备表示特殊召唤到自己场上
		local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
		-- 检查能否将tc以表侧守备表示特殊召唤到对方场上
		local b2=Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE,1-tp)
		-- 根据b1与b2向玩家提供选项「在自己场上特殊召唤」或「在对方场上特殊召唤」
		local op=aux.SelectFromOptions(tp,
			{b1,aux.Stringid(id,2)},  --"在自己场上特殊召唤"
			{b2,aux.Stringid(id,3)})  --"在对方场上特殊召唤"
		if op==1 then
			-- 在自己场上将对象超量怪兽tc表侧守备表示特殊召唤
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
		else
			-- 在对方场上将对象超量怪兽tc表侧守备表示特殊召唤
			Duel.SpecialSummon(tc,0,tp,1-tp,false,false,POS_FACEUP_DEFENSE)
		end
	end
end
