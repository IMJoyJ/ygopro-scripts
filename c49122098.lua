--マジックカード「エネミーコントローラー」
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：支付1000基本分，以对方场上1只表侧表示怪兽为对象才能发动。从以下效果选1个适用。
-- ●作为对象的怪兽破坏。
-- ●进行1只怪兽的上级召唤。那个时候，必须作为自己场上1只怪兽的代替而把作为对象的对方怪兽解放。
-- ②：自己主要阶段把墓地的这张卡除外才能发动。从卡组把1张「魔法卡「敌人操纵器」」加入手卡。
local s,id,o=GetID()
-- 注册卡片效果：记录自身卡名代码，并注册①（发动破坏或上级召唤）与②（墓地除外检索自身）两个效果。
function s.initial_effect(c)
	-- 记录这张卡的文本中记载了自身卡名「魔法卡「敌人操纵器」」（49122098）。
	aux.AddCodeList(c,id)
	-- ①：支付1000基本分，以对方场上1只表侧表示怪兽为对象才能发动。从以下效果选1个适用。●作为对象的怪兽破坏。●进行1只怪兽的上级召唤。那个时候，必须作为自己场上1只怪兽的代替而把作为对象的对方怪兽解放。这个卡名的①②的效果1回合只能有1次使用其中任意1个。【真实脚本缺陷 YGO402】此处 SetCategory(CATEGORY_SUMMON+CATEGORY_MSET) 漏掉了 CATEGORY_DESTROY，但 target 声明了 CATEGORY_DESTROY 操作信息且 activate 第71行调用了 Duel.Destroy；依赖效果分类的判定可能无法将 e1 识别为破坏效果，应补全为 CATEGORY_DESTROY+CATEGORY_SUMMON+CATEGORY_MSET。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_SUMMON+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：自己主要阶段把墓地的这张卡除外才能发动。从卡组把1张「魔法卡「敌人操纵器」」加入手卡。这个卡名的①②的效果1回合只能有1次使用其中任意1个。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"检索"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	-- 将②效果的发动代价设为公共辅助函数 aux.bfgcost（把墓地的这张卡除外）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
-- ①效果的发动代价函数：检查并支付1000点基本分。
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认自己能否支付1000点基本分。
	if chk==0 then return Duel.CheckLPCost(tp,1000) end
	-- 实际执行代价：支付1000点基本分。
	Duel.PayLPCost(tp,1000)
end
-- ①效果的对象筛选函数：筛选表侧表示的卡（在对方怪兽区检测时即对方表侧表示怪兽）。
function s.filter(c)
	return c:IsFaceup()
end
-- ①效果的对象选择与操作信息函数：校验对方场上1只表侧表示怪兽作为对象，并声明破坏操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and s.filter(chkc) end
	-- 发动前检查：确认对方怪兽区存在至少1只表侧表示怪兽可作为对象。
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己发送选择提示信息：“请选择效果的对象”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让自己在对方怪兽区选择1只表侧表示怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,s.filter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 登记当前连锁的操作信息为破坏所选的1只对方怪兽（注意：尽管这里设置了 CATEGORY_DESTROY，但 e1:SetCategory 未包含 CATEGORY_DESTROY，见 YGO402 缺陷说明）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 辅助函数：向目标怪兽 c 赋予强制作为解放对象的单卡效果 EFFECT_EXTRA_RELEASE（来源 ec），并返回该效果句柄以便后续重置。
function s.regeffect(c,ec)
	-- ●进行1只怪兽的上级召唤。那个时候，必须作为自己场上1只怪兽的代替而把作为对象的对方怪兽解放。
	local e=Effect.CreateEffect(ec)
	e:SetType(EFFECT_TYPE_SINGLE)
	e:SetCode(EFFECT_EXTRA_RELEASE)
	e:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e,true)
	return e
end
-- 上级召唤候选筛选函数：检查手卡怪兽是否可以以需要解放1只以上怪兽的方式通常召唤或盖放（配合 EFFECT_EXTRA_RELEASE 判定）。
function s.sumfilter(c)
	local res=c:IsSummonable(true,nil,1) or c:IsMSetable(true,nil,1)
	return res
end
-- ①效果处理函数：确认对象仍与连锁关联且为怪兽后，在“破坏”与“以上级召唤解放对象”两个选项中选择适用。【真实脚本缺陷 YGO402】op==1 分支第71行调用 Duel.Destroy，但 e1:SetCategory 漏写 CATEGORY_DESTROY，应补全。另：op==2 的 else 分支第111行只重置了 se 而未调用 restore()，若极端情况下未触发释放则 rse 存在残留风险。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对方怪兽对象。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsType(TYPE_MONSTER) then
		local b1=true
		local tse=s.regeffect(tc,e:GetHandler())
		-- 临时赋予对象 EFFECT_EXTRA_RELEASE 后，检查自己手卡是否存在可利用该解放进行上级召唤或盖放的怪兽，以此决定选项2是否可用。
		local b2=Duel.IsExistingMatchingCard(s.sumfilter,tp,LOCATION_HAND,0,1,nil,e)
		tse:Reset()
		-- 让自己在有效选项中选择：1=破坏作为对象的怪兽，2=进行上级召唤并把对象作为解放。
		local op=aux.SelectFromOptions(tp,
			{b1,aux.Stringid(id,2),1},  --"破坏效果"
			{b2,aux.Stringid(id,3),2})  --"上级召唤"
		if op==1 then
			-- 适用选项1：将作为对象的怪兽以效果破坏。【真实脚本缺陷 YGO402】发动型效果 e1 的 SetCategory(CATEGORY_SUMMON+CATEGORY_MSET) 未包含 CATEGORY_DESTROY，但此处执行了 Duel.Destroy(tc,REASON_EFFECT) 且 s.target 第46行声明了 CATEGORY_DESTROY 操作信息；会导致按效果自身分类检测的效果无法识别 e1 含破坏效果，应改为 CATEGORY_DESTROY+CATEGORY_SUMMON+CATEGORY_MSET。
			Duel.Destroy(tc,REASON_EFFECT)
		else
			-- 向自己发送选择提示信息：“请选择要召唤的卡”。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)  --"请选择要召唤的卡"
			tse=s.regeffect(tc,e:GetHandler())
			-- 临时赋予对象 EFFECT_EXTRA_RELEASE 后，从自己手卡选择1只可进行上级召唤或盖放的怪兽。
			local g=Duel.SelectMatchingCard(tp,s.sumfilter,tp,LOCATION_HAND,0,1,1,nil,e)
			tse:Reset()
			local sc=g:GetFirst()
			if sc then
				local se=s.regeffect(tc,e:GetHandler())
				local restored=false
				local cleanups={}
				local function restore()
					if restored then return end
					restored=true
					se:Reset()
					for _,ce in ipairs(cleanups) do
						ce:Reset()
					end
				end
				local function reg_restore(event,con)
					-- ●进行1只怪兽的上级召唤。那个时候，必须作为自己场上1只怪兽的代替而把作为对象的对方怪兽解放。以及②：自己主要阶段把墓地的这张卡除外才能发动。从卡组把1张「魔法卡「敌人操纵器」」加入手卡。
					local rse=Effect.CreateEffect(e:GetHandler())
					rse:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
					rse:SetCode(event)
					if con then
						rse:SetCondition(con)
					end
					rse:SetOperation(restore)
					-- 将用于清理 EFFECT_EXTRA_RELEASE 的全场连续监控效果 rse 注册到己方场地，在下次因召唤进行解放（EVENT_RELEASE 且 REASON_SUMMON）时自动重置。
					Duel.RegisterEffect(rse,tp)
					table.insert(cleanups,rse)
				end
				reg_restore(EVENT_RELEASE,function(e2,tp,eg,ep,ev,re,r,rp)
					return r&REASON_SUMMON~=0
				end)
				local s1=sc:IsSummonable(true,nil,1)
				local s2=sc:IsMSetable(true,nil,1)
				-- 若所选怪兽既能表侧攻击表示召唤又能里侧守备表示盖放，则让玩家选择表示形式；否则若只能召唤则直接进入召唤分支。
				if (s1 and s2 and Duel.SelectPosition(tp,sc,POS_FACEUP_ATTACK+POS_FACEDOWN_DEFENSE)==POS_FACEUP_ATTACK) or not s2 then
					-- 对所选怪兽执行通常召唤（无视通常召唤次数限制，至少使用1只祭品）。
					Duel.Summon(tp,sc,true,nil,1)
				elseif s2 then
					-- 对所选怪兽执行里侧守备表示的通常召唤盖放（无视通常召唤次数限制，至少使用1只祭品）。
					Duel.MSet(tp,sc,true,nil,1)
				else
					se:Reset()
				end
			end
		end
	end
end
-- ②效果的检索筛选函数：筛选卡号为自身（49122098）且可以加入手卡的卡。
function s.thfilter(c)
	return c:IsCode(id) and c:IsAbleToHand()
end
-- ②效果的目标函数：检查卡组是否存在可检索的同名卡并声明加入手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认自己卡组中至少有1张可加入手卡的「魔法卡「敌人操纵器」」。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记当前连锁的操作信息为从自己卡组将1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果处理函数：从自己卡组选择1张「魔法卡「敌人操纵器」」加入手卡并向对方确认。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示信息：“请选择要加入手牌的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1张可加入手卡的「魔法卡「敌人操纵器」」。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡以效果方式加入持有者手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡展示给对方确认。
		Duel.ConfirmCards(1-tp,g)
	end
end
