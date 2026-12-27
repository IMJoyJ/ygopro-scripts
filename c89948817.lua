--ジュラック・ヴォルケーノ
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：自己主要阶段才能发动。自己场上1只恐龙族怪兽破坏，从卡组把1只「朱罗纪」怪兽特殊召唤。
-- ②：对方把怪兽特殊召唤的场合，若这个回合对方是已把怪兽的效果4次以上发动则能发动。从额外卡组把1只「朱罗纪陨石兽」当作同调召唤作特殊召唤。
-- ③：自己场上的「朱罗纪」怪兽被效果破坏的场合，可以作为代替把自己墓地1只恐龙族怪兽除外。
local s,id,o=GetID()
-- 初始化「朱罗纪火山」：登记关联卡名「朱罗纪陨石兽」，注册场地发动、①起动特召、②对方特召且本回合发动4次以上怪兽效果时的同调扱特召、③破坏代替连续效果，以及全局怪兽效果发动次数统计（注意：checkop2 存在严重计数缺陷）
function s.initial_effect(c)
	-- 向卡片代码列表登记关联卡「朱罗纪陨石兽」（17548456）
	aux.AddCodeList(c,17548456)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 对应效果原文：①：自己主要阶段才能发动。自己场上1只恐龙族怪兽破坏，从卡组把1只「朱罗纪」怪兽特殊召唤。（以及“这个卡名的①②③的效果1回合各能使用1次”中①的次数限制）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_DESTROY|CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	-- 对应效果原文：②：对方把怪兽特殊召唤的场合，若这个回合对方是已把怪兽的效果4次以上发动则能发动。从额外卡组把1只「朱罗纪陨石兽」当作同调召唤作特殊召唤。（以及②的1回合1次限制）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.spcon2)
	e3:SetTarget(s.sptg2)
	e3:SetOperation(s.spop2)
	c:RegisterEffect(e3)
	-- 对应效果原文：③：自己场上的「朱罗纪」怪兽被效果破坏的场合，可以作为代替把自己墓地1只恐龙族怪兽除外。（以及③的1回合1次限制）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_DESTROY_REPLACE)
	e4:SetRange(LOCATION_FZONE)
	e4:SetCountLimit(1,id+o*2)
	e4:SetTarget(s.reptg)
	e4:SetValue(s.repval)
	c:RegisterEffect(e4)
	if not s.global_check then
		s.global_check=true
		-- 对应效果原文：若这个回合对方是已把怪兽的效果4次以上发动（全局注册监听 EVENT_CHAINING 计数与 EVENT_CHAIN_NEGATED 回退的连续效果；注意：s.checkop2 的 while 循环多计1次导致无效发动后未能真正减1，s.dfilter 额外限制了 IsFaceup()）
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_CHAINING)
		ge1:SetOperation(s.checkop1)
		-- 向全局注册监听效果发动(EVENT_CHAINING)的连续效果 ge1
		Duel.RegisterEffect(ge1,0)
		local ge2=ge1:Clone()
		ge2:SetCode(EVENT_CHAIN_NEGATED)
		ge2:SetOperation(s.checkop2)
		-- 向全局注册监听连锁发动无效(EVENT_CHAIN_NEGATED)的连续效果 ge2
		Duel.RegisterEffect(ge2,0)
	end
end
-- 全局计数累加回调：怪兽效果发动时为对应玩家注册1个持续至结束阶段的计数标识（注意：第58行误用数值返回值作为布尔条件）
function s.checkop1(e,tp,eg,ep,ev,re,r,rp)
	-- 【代码隐患 / LUA108】re:GetHandlerPlayer() 返回整数 0 或 1，Lua 中 0 也为真，不能作为有效布尔过滤条件（虽不会因此漏判玩家0，但写法不严谨）；建议直接写 if re and re:IsActiveType(TYPE_MONSTER) then 或显式判 ~=nil
	if re and re:GetHandlerPlayer() and re:IsActiveType(TYPE_MONSTER) then
		-- 为发动该怪兽效果的玩家注册1个持续到回合结束的标识，用于累加本回合怪兽效果发动次数
		Duel.RegisterFlagEffect(re:GetHandlerPlayer(),id,RESET_PHASE+PHASE_END,0,1)
	end
end
-- 全局计数回退回调：怪兽效果发动被无效时意图将对应玩家计数减1（【严重真实缺陷】第67-71行 while ra<ct do 循环了 ct 次而非 ct-1 次，当 ct>1 时重置后又完整注册了 ct 个标识，计数完全没有减少！）
function s.checkop2(e,tp,eg,ep,ev,re,r,rp)
	-- 【代码隐患 / LUA108】re:GetHandlerPlayer() 返回整数 0 或 1，Lua 中 0 也为真，不能作为有效布尔过滤条件（虽不会漏判玩家0，但属无效判断）；建议改为 if re and re:IsActiveType(TYPE_MONSTER) then
	if re and re:GetHandlerPlayer() and re:IsActiveType(TYPE_MONSTER) then
		-- 读取该玩家当前已注册的怪兽效果发动次数标识数 ct
		local ct=Duel.GetFlagEffect(re:GetHandlerPlayer(),id) or 0
		-- 清空该玩家本卡的全部怪兽效果发动次数标识
		Duel.ResetFlagEffect(re:GetHandlerPlayer(),id)
		if ct>1 then
			local ra=0
			while ra<ct do
				-- 【严重真实缺陷】所属 while ra<ct do 循环从 ra=0 执行到 ct-1 共 ct 次，导致原本意图“减1”的回退实际把计数原样补回为 ct（仅 ct==1 时因未进分支而归零）；若对方本回合发动2次以上怪兽效果后被无效发动，仍会被错误计入导致提前满足②效果条件，应改为 while ra<ct-1 do 或 ra=1
				Duel.RegisterFlagEffect(re:GetHandlerPlayer(),id,RESET_PHASE+PHASE_END,0,1)
				ra=ra+1
			end
		end
	end
end
-- ①的破坏过滤函数：要求己方怪兽为表侧表示恐龙族且破坏腾出位置后有空格（注：卡文①仅写“自己场上1只恐龙族怪兽破坏”，未限定表侧表示，此处多了 c:IsFaceup() 可能排除里侧守备表示的恐龙族怪兽）
function s.dfilter(c,tp)
	-- 检查怪兽为表侧表示恐龙族且其离场后己方主要怪兽区至少有1个空位
	return c:IsFaceup() and c:IsRace(RACE_DINOSAUR) and Duel.GetMZoneCount(tp,c)>0
end
-- ①的特召过滤函数：筛选卡组中可被本效果常规特殊召唤的「朱罗纪」怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x22) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①的目标函数：检查并登记破坏1只己方恐龙族怪兽与从卡组特召1只「朱罗纪」怪兽的操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取己方场上满足破坏条件的恐龙族怪兽组
	local g=Duel.GetMatchingGroup(s.dfilter,tp,LOCATION_MZONE,0,nil,tp)
	-- 检查场上存在可破坏的恐龙族怪兽且卡组存在可特召的「朱罗纪」怪兽
	if chk==0 then return #g>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 登记预计从场上破坏1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 登记预计从卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ①的效果处理：选择并破坏己方1只恐龙族怪兽，成功破坏且仍有空位时从卡组特殊召唤1只「朱罗纪」怪兽
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方发送“请选择要破坏的卡”的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让己方选择场上1只满足 s.dfilter 的恐龙族怪兽
	local g=Duel.SelectMatchingCard(tp,s.dfilter,tp,LOCATION_MZONE,0,1,1,nil,tp)
	-- 为选中的待破坏怪兽显示高亮选择动画
	Duel.HintSelection(g)
	-- 执行效果破坏并在成功破坏且己方怪兽区仍有空位时继续后续特召处理
	if Duel.Destroy(g,REASON_EFFECT)>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向己方发送“请选择要特殊召唤的卡”的选择提示
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让己方从卡组选择1只满足 s.spfilter 的「朱罗纪」怪兽
		local sg=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
		if #sg>0 then
			-- 将选中的「朱罗纪」怪兽以表侧表示特殊召唤到己方场上
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- ②的事件过滤函数：判定怪兽由对方(1-tp)特殊召唤
function s.cfilter(c,tp)
	return c:IsSummonPlayer(1-tp)
end
-- ②的发动条件：检查本次事件包含对方特召的怪兽，且对方本回合怪兽效果发动计数达到4次以上（注：受 checkop2 缺陷影响，对方发动被无效时计数可能虚高）
function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 判定对方特召了怪兽且对方本回合的发动次数标识数>=4
	return eg:IsExists(s.cfilter,1,nil,tp) and Duel.GetFlagEffect(1-tp,id)>=4
end
-- ②的特召过滤函数：筛选额外卡组中可当作同调召唤特召、且有额外出场格位的「朱罗纪陨石兽」
function s.spfilter2(c,e,tp)
	return c:IsCode(17548456) and c:IsType(TYPE_SYNCHRO) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
		-- 检查己方是否有供额外卡组怪兽出场的可用格位（主怪兽区或额外怪兽区）
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- ②的目标函数：检查不存在必须作为同调素材的限制且额外卡组存在可特召的「朱罗纪陨石兽」，登记操作信息
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方是否未受到必须使用指定卡作为同调素材的效果影响
	if chk==0 then return aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL)
		-- 检查额外卡组是否存在满足条件的「朱罗纪陨石兽」
		and Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 登记预计从额外卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ②的效果处理：从额外卡组选择1只「朱罗纪陨石兽」，不指定素材并以同调召唤方式特殊召唤后完成召唤手续
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查必须作为同调素材的限制
	if not aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL) then return end
	-- 向己方发送“请选择要特殊召唤的卡”的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方从额外卡组选择1只「朱罗纪陨石兽」
	local g=Duel.SelectMatchingCard(tp,s.spfilter2,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if tc then
		tc:SetMaterial(nil)
		-- 以同调召唤方式(SUMMON_TYPE_SYNCHRO)将其表侧特殊召唤，成功后调用 CompleteProcedure 完成正规召唤手续
		if Duel.SpecialSummon(tc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)>0 then
			tc:CompleteProcedure()
		end
	end
end
-- ③的代破对象过滤函数：判定位于己方怪兽区、表侧表示且因效果破坏（非代替破坏原因）的「朱罗纪」怪兽
function s.repfilter(c,tp)
	return c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:IsControler(tp) and c:IsType(TYPE_MONSTER) and c:IsSetCard(0x22) and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
-- ③的代替代价过滤函数：判定墓地中可被除外的恐龙族怪兽
function s.rmfilter(c)
	return c:IsRace(RACE_DINOSAUR) and c:IsAbleToRemove()
end
-- ③的代破目标函数：检查是否满足代破条件并在询问玩家同意后除外墓地1只恐龙族怪兽代替破坏（支持同时破坏多只时一并代替，与官方 FAQ 一致）
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return eg:IsExists(s.repfilter,1,nil,tp)
		-- 检查己方墓地是否存在可被除外的恐龙族怪兽
		and Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 询问己方是否发动「朱罗纪火山」的破坏代替效果
	if Duel.SelectEffectYesNo(tp,e:GetHandler(),96) then
		-- 向己方发送“请选择要除外的卡”的选择提示
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 让己方从墓地选择1只恐龙族怪兽
		local g=Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_GRAVE,0,1,1,nil)
		-- 以效果及代替破坏原因(REASON_EFFECT+REASON_REPLACE)将选中的恐龙族怪兽表侧除外
		Duel.Remove(g,POS_FACEUP,REASON_EFFECT+REASON_REPLACE)
		return true
	end
	return false
end
-- 返回被代替破坏的卡片判定函数，供引擎逐张确认受保护的己方「朱罗纪」怪兽
function s.repval(e,c)
	return s.repfilter(c,e:GetHandlerPlayer())
end
