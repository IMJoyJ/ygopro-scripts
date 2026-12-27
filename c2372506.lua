--カオスシルクハット
-- 效果：
-- ①：对方把怪兽的效果·通常魔法·通常陷阱卡发动时才能发动。从卡组把3张卡名不同的魔法·陷阱卡作为卡名当作「混沌礼帽」使用的通常怪兽（魔法师族·暗·8星·攻/守0），和有「光与暗的仪式」的卡名记述的自己的主要怪兽区域1只怪兽混合洗切并里侧守备表示盖放。那之后，那个对方发动的效果变成「对方场上1只里侧守备表示怪兽破坏」。
local s,id,o=GetID()
-- 注册卡片初始效果：记录「光与暗的仪式」(33599853)的卡名记述，并注册作为①效果的发动型陷阱效果
function s.initial_effect(c)
	-- 记录卡名记述列表：注明本卡文本中记载了「光与暗的仪式」(33599853)
	aux.AddCodeList(c,33599853)
	-- ①：对方把怪兽的效果·通常魔法·通常陷阱卡发动时才能发动。从卡组把3张卡名不同的魔法·陷阱卡作为卡名当作「混沌礼帽」使用的通常怪兽（魔法师族·暗·8星·攻/守0），和有「光与暗的仪式」的卡名记述的自己的主要怪兽区域1只怪兽混合洗切并里侧守备表示盖放。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_POSITION+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 定义发动条件函数：仅当对方发动怪兽效果，或发动通常魔法·通常陷阱卡的卡片发动时返回真
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	if re:GetHandlerPlayer()~=1-tp then return false end
	local rc=re:GetHandler()
	return ((rc:GetType()==TYPE_TRAP or rc:GetType()==TYPE_SPELL) and re:IsHasType(EFFECT_TYPE_ACTIVATE)) or re:IsActiveType(TYPE_MONSTER)
end
-- 定义自己场上目标怪兽过滤函数：检查是否记述了「光与暗的仪式」、位于主要怪兽区域且能够变成里侧表示
function s.filter(c)
	-- 判定卡片文本记述了「光与暗的仪式」(33599853)、区域序号小于5（主要怪兽区域）且可转为里侧表示
	return aux.IsCodeListed(c,33599853) and c:GetSequence()<5 and c:IsCanTurnSet()
end
-- 定义卡组特召过滤函数：检查魔法·陷阱卡能否被当作「混沌礼帽」通常怪兽（8星·魔法师族·暗·攻守0）以里侧守备表示特殊召唤
function s.spfilter(c,e,tp)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
		-- 检查玩家能否按指定参数（卡名「混沌礼帽」、通常陷阱怪兽类型、8星、魔法师族、暗属性、攻守0）特殊召唤怪兽
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id,0xcf,TYPES_NORMAL_TRAP_MONSTER,0,0,8,RACE_SPELLCASTER,ATTRIBUTE_DARK)
		and c:IsCanBeSpecialSummoned(e,0,tp,true,true,POS_FACEDOWN_DEFENSE)
end
-- 定义发动目标检测函数：检查自己主要怪兽区有满足条件怪兽、未受青眼精灵龙多体特召限制、有至少3个空位，且卡组有至少3张卡名不同的魔法·陷阱卡
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 从自己卡组获取所有满足特召过滤条件的魔法·陷阱卡卡片组 g
	local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_DECK,0,nil,e,tp)
	-- 发动时点检查：确认自己怪兽区存在至少1只符合条件的有「光与暗的仪式」记述的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_MZONE,0,1,nil)
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		and not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己主要怪兽区域是否至少有3个空位（>2）
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>2
		and g:GetClassCount(Card.GetCode)>=3
	end
	-- 设置操作信息声明将特殊召唤3只怪兽；【真实脚本缺陷 YGO266】第6参数 target_param 误填为 0 而非 LOCATION_DECK，且第9行未声明 CATEGORY_DECKDES，导致《灰流丽》(c14558127)无法通过 GetOperationInfo 判定此效果会从卡组特殊召唤并因此无法连锁
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,3,tp,0)
end
-- 定义效果处理函数：复核特召限制与空位及卡组数量后，选择自己1只符合条件怪兽盖放并与卡组特召的3张魔陷怪兽混合洗切，最后改写对方连锁效果为破坏对方场上1只里侧守备怪兽
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	-- 处理时再次确认自己主要怪兽区域空位不少于3格，不足则直接终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<3 then return end
	-- 处理时重新从自己卡组获取满足特召条件的魔法·陷阱卡卡片组 g
	local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_DECK,0,nil,e,tp)
	-- 检查卡片组 g 中能否选出3张卡名互不相同的卡，不能则终止处理
	if not g:CheckSubGroup(aux.dncheck,3,3) then return end
	-- 设置玩家选择卡片的提示信息为“请选择效果的对象”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 从自己怪兽区域不取对象选择1只符合条件的怪兽作为混合盖放的怪兽
	local g2=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
	local tc=g2:GetFirst()
	if not tc or tc:IsImmuneToEffect(e) then return end
	-- 设置玩家选择卡片的提示信息为“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从卡片组 g 中选择3张卡名互不相同的魔法·陷阱卡
	local sg=g:SelectSubGroup(tp,aux.dncheck,false,3,3)
	if not sg or sg:GetCount()~=3 then return end
	-- 向双方提示被选中的自己怪兽 g2
	Duel.HintSelection(g2)
	if tc:IsFaceup() then
		-- 若所选怪兽为表侧表示，将其变更为里侧守备表示
		Duel.ChangePosition(tc,POS_FACEDOWN_DEFENSE)
		-- 获取被连锁的对方效果 ce，用于后续解除该怪兽与对方效果的关联
		local ce=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_EFFECT)
		tc:ReleaseEffectRelation(ce)
	end
	-- 遍历选出的3张魔法·陷阱卡 sg 逐张执行特殊召唤与属性改写
	for sc in aux.Next(sg) do
		-- 以里侧守备表示从卡组特殊召唤该魔法·陷阱卡（无视召唤条件与苏生限制）；【真实脚本缺陷 YGO266】此处执行了从卡组特殊召唤，但第38行 SetOperationInfo 的位置参数误写为 0（应为 LOCATION_DECK）且未声明相关卡组分类，经核查《灰流丽》(c14558127)脚本判定逻辑，这会导致《灰流丽》无法识别并连锁此卡
		Duel.SpecialSummonStep(sc,0,tp,tp,true,true,POS_FACEDOWN_DEFENSE)
		-- 作为卡名当作「混沌礼帽」使用的通常怪兽（魔法师族·暗·8星·攻/守0），和有「光与暗的仪式」的卡名记述的自己的主要怪兽区域1只怪兽混合洗切并里侧守备表示盖放。那之后，那个对方发动的效果变成「对方场上1只里侧守备表示怪兽破坏」。
		local e1=Effect.CreateEffect(sc)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(TYPE_NORMAL+TYPE_MONSTER)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		sc:RegisterEffect(e1,true)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_CHANGE_LEVEL)
		e2:SetValue(8)
		sc:RegisterEffect(e2,true)
		local e3=e1:Clone()
		e3:SetCode(EFFECT_CHANGE_RACE)
		e3:SetValue(RACE_SPELLCASTER)
		sc:RegisterEffect(e3,true)
		local e4=e1:Clone()
		e4:SetCode(EFFECT_CHANGE_ATTRIBUTE)
		e4:SetValue(ATTRIBUTE_DARK)
		sc:RegisterEffect(e4,true)
		local e5=e1:Clone()
		e5:SetCode(EFFECT_SET_BASE_ATTACK)
		e5:SetValue(0)
		sc:RegisterEffect(e5,true)
		local e6=e1:Clone()
		e6:SetCode(EFFECT_SET_BASE_DEFENSE)
		e6:SetValue(0)
		sc:RegisterEffect(e6,true)
		local e7=e1:Clone()
		e7:SetCode(EFFECT_CHANGE_CODE)
		e7:SetValue(id)
		sc:RegisterEffect(e7,true)
	end
	-- 结束分解式特殊召唤流程，统一结算全部3只特殊召唤完成
	Duel.SpecialSummonComplete()
	-- 将从卡组特殊召唤的3张魔法·陷阱卡向对方确认
	Duel.ConfirmCards(1-tp,sg)
	sg:AddCard(tc)
	-- 将里侧怪兽 tc 与刚特召的3张里侧卡混合并洗切位置
	Duel.ShuffleSetCard(sg)
	local tg=Group.CreateGroup()
	-- 将对方连锁 ev 的对象卡片组清空
	Duel.ChangeTargetCard(ev,tg)
	-- 将对方连锁 ev 的效果处理函数改写为 s.repop
	Duel.ChangeChainOperation(ev,s.repop)
end
-- 定义被改写后的效果处理函数：选择对方场上1只里侧怪兽并破坏
function s.repop(e,tp,eg,ep,ev,re,r,rp)
	-- 设置玩家选择卡片的提示信息为“请选择要破坏的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从对方怪兽区域选择1只里侧表示怪兽（注：这里用 Card.IsFacedown 未额外限制守备表示，因里侧表示怪兽在规则上绝大多数为里侧守备表示）
	local g=Duel.SelectMatchingCard(tp,Card.IsFacedown,tp,0,LOCATION_MZONE,1,1,nil)
	if g:GetCount()>0 then
		-- 向双方提示被选中准备破坏的怪兽 g
		Duel.HintSelection(g)
		-- 以效果破坏选中的里侧表示怪兽 g
		Duel.Destroy(g,REASON_EFFECT)
	end
end
