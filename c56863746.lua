--竜儀巧－メテオニス＝DAD
-- 效果：
-- 「流星辉巧群」降临
-- ①：自己场上的其他的「龙辉巧」怪兽不会被对方的效果破坏。
-- ②：1回合最多2次，对方把怪兽的效果发动时，攻击力合计直到变成那只怪兽的原本攻击力以上为止从自己墓地把「龙辉巧」怪兽除外才能发动。那个发动无效并破坏。
-- ③：仪式召唤的这张卡被对方破坏的场合才能发动。从手卡·卡组把1只攻击力4000的仪式怪兽当作仪式召唤作特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：关联卡名「流星辉巧群」(22398665)、启用苏生限制，并注册①他怪效破抗性 e1、②除外墓地「龙辉巧」康怪效 e2 与③被破坏特召4000攻仪式怪兽 e3
function s.initial_effect(c)
	-- 记录这张卡的效果文本上记载了卡号 22398665（「流星辉巧群」）
	aux.AddCodeList(c,22398665)
	c:EnableReviveLimit()
	-- ①：自己场上的其他的「龙辉巧」怪兽不会被对方的效果破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.indtg)
	-- 设置效破抗性的 value 函数为 aux.indoval（仅不会被对方的卡的效果破坏）
	e1:SetValue(aux.indoval)
	c:RegisterEffect(e1)
	-- ②：1回合最多2次，对方把怪兽的效果发动时，攻击力合计直到变成那只怪兽的原本攻击力以上为止从自己墓地把「龙辉巧」怪兽除外才能发动。那个发动无效并破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"怪兽效果无效并破坏"
	e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(2)
	e2:SetCondition(s.discon)
	e2:SetCost(s.discost)
	e2:SetTarget(s.distg)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)
	-- ③：仪式召唤的这张卡被对方破坏的场合才能发动。从手卡·卡组把1只攻击力4000的仪式怪兽当作仪式召唤作特殊召唤。（脚本缺陷/YGO316：e3:SetCategory 误写为 CATEGORY_TOHAND，与实际特殊召唤效果及 sptg 中的 CATEGORY_SPECIAL_SUMMON 不符，属复制粘贴错误，应改为 CATEGORY_SPECIAL_SUMMON）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"特殊召唤"
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- ①效果的 target 过滤函数：影响自己场上这张卡以外且带有「龙辉巧」(0x154)字段的怪兽
function s.indtg(e,c)
	return c~=e:GetHandler() and c:IsSetCard(0x154)
end
-- ②效果的 condition 条件函数：判断是否为对方发动的怪兽效果、该发动可被无效，且自身未处于战斗破坏确定状态
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查连锁发动者是否为对方(ep==1-tp)、发动效果类型是否为怪兽且该发动可以被无效
	return ep==1-tp and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainNegatable(ev)
		and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
end
-- ②效果的 cost 代价函数：通过 SetLabel(100) 标记进入完整代价支付流程（实际除外操作移至 distg 内根据对象怪兽攻击力动态完成）
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(100)
	if chk==0 then return true end
end
-- 过滤函数：筛选墓地中可作为代价除外的「龙辉巧」怪兽（当目标原本攻击力大于0时要求攻击力大于0以避免无效多选）
function s.costfilter(c,atk)
	return c:IsSetCard(0x154) and c:IsType(TYPE_MONSTER) and (atk==0 or c:IsAttackAbove(1)) and c:IsAbleToRemoveAsCost()
end
-- 子集选择校验函数：要求所选墓地怪兽攻击力合计不少于目标原本攻击力 atk；若 atk 为0则只选1只，否则不允许存在移除后合计仍 >= atk 的多余怪兽
function s.fselect(g,atk)
	local sum=g:GetSum(Card.GetAttack)
	return sum>=atk and (atk==0 and g:GetCount()==1 or not g:IsExists(Card.IsAttackBelow,1,nil,sum-atk))
end
-- ②效果的 target 函数：计算对方发动效果怪兽的原本攻击力，校验并让己方从墓地选择合计攻击力满足要求的「龙辉巧」怪兽除外作为代价，同时登记无效发动与破坏操作信息
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	local atk=0
	if re:GetHandler():IsLocation(LOCATION_MZONE) then
		atk=re:GetHandler():GetBaseAttack()
	else
		atk=re:GetHandler():GetTextAttack()
	end
	-- 获取自己墓地中所有满足 costfilter 条件的「龙辉巧」怪兽组成候选组 g
	local g=Duel.GetMatchingGroup(s.costfilter,tp,LOCATION_GRAVE,0,nil,atk)
	if chk==0 then
		if e:GetLabel()~=100 then return false end
		return g:CheckSubGroup(s.fselect,1,#g,atk)
	end
	-- 向己方玩家发送选择提示信息：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	local sg=g:SelectSubGroup(tp,s.fselect,false,1,#g,atk)
	-- 将玩家选中的墓地「龙辉巧」怪兽组 sg 以表侧表示作为代价除外(REASON_COST)
	Duel.Remove(sg,POS_FACEUP,REASON_COST)
	-- 登记将对方怪兽效果的发动无效(CATEGORY_NEGATE)的操作信息
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 若对方发动效果的怪兽卡仍可破坏且与连锁保持联系，则登记破坏该卡(CATEGORY_DESTROY)的操作信息
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- ②效果的 operation 处理函数：无效对方的怪兽效果发动，若成功且该卡仍与效果保持联系则将其破坏
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁 ev 的发动无效；若成功且发动源卡片仍与效果 re 保持联系则进入破坏处理
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 将对方发动效果的怪兽卡 eg 以效果原因(REASON_EFFECT)破坏
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
-- ③效果的 condition 条件函数：判断这张卡是否是在自己怪兽区控制下、以仪式召唤状态被对方破坏
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return rp==1-tp and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE)
		and c:IsSummonType(SUMMON_TYPE_RITUAL)
end
-- 过滤函数：筛选攻击力恰好为4000的仪式怪兽，且可当作仪式召唤无视召唤条件限制地被特殊召唤
function s.spfilter(c,e,tp)
	return c:IsAttack(4000) and c:IsType(TYPE_RITUAL) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)
end
-- ③效果的 target 函数：检查自己怪兽区有空位且手卡·卡组存在满足条件的攻击力4000仪式怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检测：检查自己主要/额外怪兽区是否还有至少1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 继续检测自己手卡·卡组中是否存在至少1只可被当作仪式召唤特殊召唤的攻击力4000仪式怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,e,tp) end
	-- 登记从自己手卡·卡组特殊召唤1只怪兽的操作信息(CATEGORY_SPECIAL_SUMMON)。（脚本缺陷/YGO316：此处正确声明了 CATEGORY_SPECIAL_SUMMON，但第 34 行初始化 e3 时误写成了 e3:SetCategory(CATEGORY_TOHAND)，导致 SetCategory 与实际效果及 SetOperationInfo 严重不一致，会使依赖分类检测的效果或 AI 误判）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- ③效果的 operation 处理函数：从手卡·卡组选择1只攻击力4000的仪式怪兽当作仪式召唤特殊召唤并完成召唤手续
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次确认自己怪兽区有可用空格，否则直接结束
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向己方玩家发送选择提示信息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方玩家从手卡·卡组选择1只满足条件的攻击力4000仪式怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if tc then
		tc:SetMaterial(nil)
		-- 将所选仪式怪兽 tc 以表侧表示当作仪式召唤特殊召唤到己方场上（后续调用 CompleteProcedure 完成正规召唤标记）
		Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
		tc:CompleteProcedure()
	end
end
