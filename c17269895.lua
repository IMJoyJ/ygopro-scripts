--覇者の鳴動
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，在对方把10只以上的怪兽特殊召唤的回合，不能对应这张卡的发动让效果发动。
-- ①：让这个回合对方特殊召唤的怪兽数量的以下效果各适用。
-- ●1只以上：自己的墓地·除外状态的1只暗属性同调怪兽特殊召唤。
-- ●3只以上：直到下次的自己回合的结束时为止的期间，自己的怪兽区域的「红莲魔龙」不受对方发动的效果影响。
-- ●5只以上：对方场上的怪兽全部变成里侧守备表示。
local s,id,o=GetID()
-- 初始化卡片效果：关联「红莲魔龙」卡号、注册①发动效果，并注册全局永续监听效果以统计双方本回合特殊召唤怪兽数量
function s.initial_effect(c)
	-- 在卡片信息中记录记载了「红莲魔龙」(70902743)的卡名
	aux.AddCodeList(c,70902743)
	-- 这个卡名的卡在1回合只能发动1张，在对方把10只以上的怪兽特殊召唤的回合，不能对应这张卡的发动让效果发动。①：让这个回合对方特殊召唤的怪兽数量的以下效果各适用。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_POSITION+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	if not s.global_check then
		s.global_check=true
		-- 注册全局监听效果ge1记录本回合各方特殊召唤怪兽的次数，并在target/activate中按对方特召次数ct依次判定并适用各档效果（1只以上：特召暗属性同调；3只以上：赋予红莲魔龙抗性；5只以上：对方怪兽全盖放；10只以上：发动时封锁连锁）
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_SPSUMMON_SUCCESS)
		ge1:SetOperation(s.checkop)
		-- 向全局环境注册ge1，用于在整个决斗期间持续统计特殊召唤事件
		Duel.RegisterEffect(ge1,0)
	end
end
-- 全局监听回调函数：遍历本次特殊召唤成功的每一只怪兽，为其召唤玩家注册1个回合结束重置的标识效果
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	while tc do
		-- 每特殊召唤成功1只怪兽，就给其召唤玩家注册1次本回合结束重置的FlagEffect(id)计数
		Duel.RegisterFlagEffect(tc:GetSummonPlayer(),id,RESET_PHASE+PHASE_END,0,1)
		tc=eg:GetNext()
	end
end
-- 暗属性同调怪兽过滤函数：检查卡片是否为表侧表示或墓地的暗属性同调怪兽，且可以被特殊召唤
function s.spfilter(c,e,tp)
	return c:IsFaceupEx() and c:IsAttribute(ATTRIBUTE_DARK) and c:IsType(TYPE_SYNCHRO) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 里侧守备过滤函数：检查对方场上的怪兽是否为表侧表示且可以被变为里侧守备表示
function s.posfilter(c)
	return c:IsFaceup() and c:IsCanTurnSet()
end
-- ①效果目标函数：读取对方本回合特召次数ct，检查1只以上/3只以上/5只以上三档至少有一档可执行；登记特召与盖放操作信息，并在10只以上且从手卡/盖放正规发动时限制连锁
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取对方本回合已经特殊召唤的怪兽总数ct
	local ct=Duel.GetFlagEffect(1-tp,id)
	-- 检查1只以上分支是否可执行：ct>=1、自己怪兽区有空位且自己墓地·除外状态有可特召的暗属性同调怪兽
	local b1=ct>=1 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认自己墓地或除外状态存在至少1只符合条件的暗属性同调怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
	-- 检查3只以上分支是否可执行：ct>=3且本回合/上次自己回合结束前尚未适用过抗性效果
	local b2=ct>=3 and Duel.GetFlagEffect(tp,id+o)==0
	-- 检查5只以上分支是否可执行：ct>=5且对方场上存在至少1只表侧表示且可变为里侧守备表示的怪兽
	local b3=ct>=5 and Duel.IsExistingMatchingCard(s.posfilter,tp,0,LOCATION_MZONE,1,nil)
	if chk==0 then return b1 or b2 or b3 end
	-- 向系统登记从自己墓地·除外状态特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
	-- 获取对方场上所有表侧表示且可变为里侧守备表示的怪兽
	local g=Duel.GetMatchingGroup(s.posfilter,tp,0,LOCATION_MZONE,nil)
	if ct>=5 and g:GetCount()>0 then
		-- 当对方本回合特召数不少于5且存在可盖放的对方怪兽时，向系统登记改变表示形式的操作信息
		Duel.SetOperationInfo(0,CATEGORY_POSITION,g,g:GetCount(),0,0)
	end
	if ct>=10 and e:IsCostChecked() and e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		-- 对方本回合特召10只以上怪兽且为卡片正规发动时，禁止任何玩家对应这张卡的发动连锁发动效果
		Duel.SetChainLimit(aux.FALSE)
	end
end
-- ①效果处理函数（1只以上分支）：若条件满足则从自己墓地·除外状态（过滤王家长眠之谷）选1只暗属性同调怪兽特殊召唤，并标记flag用于后续BreakEffect
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时重新获取对方本回合特殊召唤的怪兽总数ct
	local ct=Duel.GetFlagEffect(1-tp,id)
	local flag=false
	-- 检查是否满足1只以上分支（ct>=1）且自己怪兽区域至少有1个空位
	if ct>=1 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地·除外状态是否存在不受王家长眠之谷影响且符合条件的暗属性同调怪兽
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) then
		-- 向自己玩家显示提示信息“请选择要特殊召唤的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家从自己墓地·除外状态（过滤王家长眠之谷）选择1只符合条件的暗属性同调怪兽
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 将所选的暗属性同调怪兽以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
			flag=true
		end
	end
	-- 检查3只以上分支：ct>=3且自己尚未叠加过该抗性标识（id+o）
	if ct>=3 and Duel.GetFlagEffect(tp,id+o)==0 then
		-- 若前面实际适用过特召效果，则插入BreakEffect使后续抗性适用视为不同时处理
		if flag then Duel.BreakEffect() end
		flag=true
		-- ●3只以上：直到下次的自己回合的结束时为止的期间，自己的怪兽区域的「红莲魔龙」不受对方发动的效果影响。●5只以上：对方场上的怪兽全部变成里侧守备表示。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(id,1))  --"「霸者的鸣动」适用中"
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_IMMUNE_EFFECT)
		-- 【脚本缺陷/YGO335】为全局效果e1设置了EFFECT_FLAG_CLIENT_HINT但未同时设置EFFECT_FLAG_PLAYER_TARGET；经核查ocgcore源码field.cpp，注册全局效果时必须同时具备这两个标志才会发送MSG_PLAYER_HINT，因此客户端永不显示「霸者的鸣动」适用中提示（因本效果使用SetTargetRange(LOCATION_MZONE,0)作用于怪兽区，通常应另建带EFFECT_FLAG_PLAYER_TARGET的占位提示效果来显示）
		e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
		e1:SetTargetRange(LOCATION_MZONE,0)
		-- 将免疫效果的作用目标限定为卡号为70902743（「红莲魔龙」）的怪兽
		e1:SetTarget(aux.TargetBoolFunction(Card.IsCode,70902743))
		e1:SetValue(s.efilter)
		e1:SetReset(RESET_PHASE+PHASE_END+RESET_SELF_TURN)
		-- 将赋予「红莲魔龙」效果免疫的全局效果e1注册给发动玩家tp
		Duel.RegisterEffect(e1,tp)
		-- 给发动玩家tp注册持续至自己回合结束的标识(id+o)，防止重复叠加同一抗性效果
		Duel.RegisterFlagEffect(tp,id+o,RESET_PHASE+PHASE_END+RESET_SELF_TURN,0,1)
	end
	if ct>=5 then
		-- 若前面实际适用过特召或抗性效果，则插入BreakEffect使后续盖放对方怪兽视为不同时处理
		if flag then Duel.BreakEffect() end
		-- 获取对方场上所有当前表侧表示且可以被变为里侧守备表示的怪兽
		local g=Duel.GetMatchingGroup(s.posfilter,tp,0,LOCATION_MZONE,nil)
		if g:GetCount()>0 then
			-- 在存在可盖放怪兽时再次插入BreakEffect中断处理
			Duel.BreakEffect()
			-- 将对方场上符合条件的所有怪兽变为里侧守备表示
			Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE)
		end
	end
end
-- 免疫过滤函数：仅免疫由对方玩家发动的效果（控制者不等于效果拥有者且该效果是入连锁发动的效果）
function s.efilter(e,re)
	return e:GetHandlerPlayer()~=re:GetOwnerPlayer() and re:IsActivated()
end
