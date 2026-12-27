--古代の機械工場
-- 效果：
-- 选择手卡1张名字带有「古代的机械」的怪兽卡。把墓地中合计为选择的卡2倍等级数量的名字带有「古代的机械」的卡从游戏中除外。选择的卡在这个回合召唤时不需要祭品。
function c30435145.initial_effect(c)
	-- 选择手卡1张名字带有「古代的机械」的怪兽卡。把墓地中合计为选择的卡2倍等级数量的名字带有「古代的机械」的卡从游戏中除外。（【脚本缺陷/YGO402】e1 漏设 e1:SetCategory(CATEGORY_REMOVE)：target 已登记 CATEGORY_REMOVE 且效果处理明确以效果除外墓地卡片，但未声明分类会导致依赖效果分类判定的卡片无法识别此卡为除外效果，应在初始化时补上 e1:SetCategory(CATEGORY_REMOVE)）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c30435145.target)
	e1:SetOperation(c30435145.operation)
	c:RegisterEffect(e1)
end
-- 筛选条件：等级5以上、卡名含有「古代的机械」，且墓地存在等级合计等于其2倍等级的卡子集
function c30435145.filter(c,g)
	return c:IsLevelAbove(5) and c:IsSetCard(0x7) and g:CheckWithSumEqual(Card.GetLevel,c:GetLevel()*2,1,99)
end
-- 筛选墓地中等级大于0、卡名含有「古代的机械」且可以被除外的卡
function c30435145.rfilter(c)
	return c:GetLevel()>0 and c:IsSetCard(0x7) and c:IsAbleToRemove()
end
-- 发动检查与信息登记：确认墓地存在可组合出所需等级合计的「古代的机械」卡及手卡对应5星以上怪兽，并设置除外操作信息
function c30435145.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取自己墓地所有符合条件的「古代的机械」卡片组
		local rg=Duel.GetMatchingGroup(c30435145.rfilter,tp,LOCATION_GRAVE,0,nil)
		-- 检查自己手卡是否存在满足等级与墓地除外条件组合的「古代的机械」怪兽
		return Duel.IsExistingMatchingCard(c30435145.filter,tp,LOCATION_HAND,0,1,nil,rg)
	end
	-- 设置当前连锁的操作信息：预计将自己墓地的卡（至少1张）除外
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_GRAVE)
end
-- 效果处理：从手卡选1只满足条件的怪兽给对方确认并洗切手卡，从墓地选合计等级为其2倍的卡效果除外，并赋予该怪兽本回合无需解放召唤的效果
function c30435145.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己墓地所有符合条件的「古代的机械」卡片组
	local rg=Duel.GetMatchingGroup(c30435145.rfilter,tp,LOCATION_GRAVE,0,nil)
	-- 提示自己从手卡选择一张名字带有「古代的机械」的怪兽卡
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(30435145,1))  --"请选择一张名字带有「古代的机械」的怪兽卡"
	-- 从自己手卡中选择1张满足条件的「古代的机械」怪兽卡
	local g=Duel.SelectMatchingCard(tp,c30435145.filter,tp,LOCATION_HAND,0,1,1,nil,rg)
	local tc=g:GetFirst()
	if tc then
		-- 将选中的手卡怪兽展示给对方玩家确认
		Duel.ConfirmCards(1-tp,tc)
		-- 手动洗切自己的手卡
		Duel.ShuffleHand(tp)
		-- 提示自己选择要从墓地除外的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		local sg=rg:SelectWithSumEqual(tp,Card.GetLevel,tc:GetLevel()*2,1,99)
		-- 将选中的合计等级为2倍的「古代的机械」卡片组以表侧表示效果除外（【脚本缺陷/YGO402】所属效果 e1 漏设 e1:SetCategory(CATEGORY_REMOVE)，而 target 第23行已设置 CATEGORY_REMOVE 操作信息；实战中检测 CATEGORY_REMOVE 的对应效果将无法识别该发动，需在 e1 初始化处补齐 SetCategory(CATEGORY_REMOVE)）
		Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
		-- 选择的卡在这个回合召唤时不需要祭品。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(30435145,0))  --"不使用解放召唤"
		e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SUMMON_PROC)
		e1:SetCondition(c30435145.ntcon)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
-- 定义无需解放的召唤手续判定条件函数
function c30435145.ntcon(e,c,minc)
	if c==nil then return true end
	-- 当无需解放召唤且怪兽等级5以上、自己场上存在可用怪兽区空位时成立
	return minc==0 and c:IsLevelAbove(5) and Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
end
