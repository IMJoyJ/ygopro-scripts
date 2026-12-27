--無垢なる予幻視
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从卡组把1只「无垢者 米底乌斯」送去墓地才能发动。把对方卡组最上面的卡确认，回到卡组最上面或最下面。
-- ②：把墓地的这张卡除外，以自己场上1只表侧表示怪兽为对象，宣言种族和属性各1个才能发动。那只怪兽直到对方回合结束时变成宣言的种族·属性。
-- [特别提示] 卡密映射历史特别提示：2025年4月日版 DUAD-JP 首印将《神艺学都》(DUAD-JP054)与《无垢预幻视》(DUAD-JP055)左下角8位密码印反（首印：74733322=神艺学都，48739627=无垢预幻视）。
-- [特别提示] 2026年10月日版复刻 26WP-JP204《无垢预幻视》时官方将卡面密码勘误为 74733322，欧美资料站（Yugipedia/YGOPRODeck/Master Duel Meta）随之改用 48739627=神艺学都、74733322=无垢预幻视；但全球 YGOPro/MyCard/MDPro3/百鸽/EdoPro 模拟器为兼容既有 .ydk 卡组与 .yrp 录像，目前仍沿用首印映射（本脚本 c48739627.lua = 无垢预幻视）。将来可能改回也可能因迁移成本长期维持现状，查资料或跨库引用卡号时请务必核对。
local s,id,o=GetID()
-- 初始化卡片效果：登记「无垢者 米底乌斯」卡名记载，并注册①效果（发动送墓检视对方卡组顶）与②效果（墓地除外变更自己怪兽种族·属性），两效果分别以 id 和 id+o 限制1回合各1次（注：本文件卡密 48739627 沿用 YGOPro/EdoPro 首印映射，详见顶部特别提示）
function s.initial_effect(c)
	-- 登记本卡文本中记载了「无垢者 米底乌斯」(97556336)的卡名
	aux.AddCodeList(c,97556336)
	-- 这个卡名的①②的效果1回合各能使用1次。①：从卡组把1只「无垢者 米底乌斯」送去墓地才能发动。把对方卡组最上面的卡确认，回到卡组最上面或最下面。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外，以自己场上1只表侧表示怪兽为对象，宣言种族和属性各1个才能发动。那只怪兽直到对方回合结束时变成宣言的种族·属性。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"变更属性"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id+o)
	-- 设置②效果的发动代价为将墓地的这张卡除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.ratg)
	e2:SetOperation(s.raop)
	c:RegisterEffect(e2)
end
-- ①效果代价过滤条件：可作为代价送去墓地的「无垢者 米底乌斯」(97556336)
function s.cfilter(c)
	return c:IsFaceupEx() and c:IsCode(97556336) and c:IsAbleToGraveAsCost()
end
-- ①效果的发动代价：检查并从自己卡组选择1只「无垢者 米底乌斯」送去墓地
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组中是否存在至少1只可作为代价送去墓地的「无垢者 米底乌斯」
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 提示发动者选择要送去墓地的卡片
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让发动者从自己卡组选择1只「无垢者 米底乌斯」
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_DECK,0,1,1,nil)
	-- 将选择的「无垢者 米底乌斯」作为发动代价送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- ①效果的发动目标准备：检查对方卡组是否有卡并记录发动者为目标玩家
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方卡组中是否存在至少1张卡（对方卡组为0时无法发动）
	if chk==0 then return Duel.GetFieldGroupCount(1-tp,LOCATION_DECK,0)>0 end
	-- 将发动者设为当前连锁的目标玩家
	Duel.SetTargetPlayer(tp)
end
-- ①效果处理函数：确认对方卡组最上面1张卡，并由发动者决定放回卡组最上面或最下面
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 读取发动时记录的目标玩家
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	-- 获取目标玩家的对方卡组最上面1张卡
	local g=Duel.GetDecktopGroup(1-p,1)
	if g:GetCount()>0 then
		-- 向发动者展示确认对方卡组最上面的那张卡
		Duel.ConfirmCards(p,g)
		local tc=g:GetFirst()
		-- 让发动者选择将该卡放回卡组最上面（选项0）或放回卡组最下面（选项1）
		local opt=Duel.SelectOption(p,aux.Stringid(id,2),aux.Stringid(id,3))  --"返回卡组最上面/返回卡组最下面"
		if opt==1 then
			-- 选择放回卡组最下面时，将该卡移动到对方卡组底端（opt=1 对应 SEQ_DECKBOTTOM）
			Duel.MoveSequence(tc,opt)
		end
	end
end
-- ②效果对象过滤条件：自己场上表侧表示的怪兽，且其种族或属性至少有一项未占满全部种类（保证宣言后能产生有效变化）
function s.rafilter(c)
	return c:IsFaceup() and ((RACE_ALL&~c:GetRace())~=0 or (ATTRIBUTE_ALL&~c:GetAttribute())~=0)
end
-- ②效果的取对象与宣言准备：选择自己场上1只符合条件的表侧表示怪兽，按不能与原种族·属性完全相同的原则依次宣言1个种族与1个属性并存入效果标签
function s.ratg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc:IsFaceup() end
	-- 检查自己场上是否存在至少1只满足条件的可取对象表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(s.rafilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 提示发动者选择自己场上1只表侧表示怪兽作为对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让发动者选择自己场上1只满足条件的表侧表示怪兽作为对象并取得该卡
	local tc=Duel.SelectTarget(tp,s.rafilter,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
	local race,att
	-- 提示发动者宣言1个种族
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RACE)  --"请选择要宣言的种族"
	if ATTRIBUTE_ALL&~tc:GetAttribute()==0 then
		-- 若对象怪兽已持有全部属性而无法通过属性产生变化，则限定只能宣言与当前不同的种族
		race=Duel.AnnounceRace(tp,1,RACE_ALL&~tc:GetRace())
	else
		-- 否则允许从全部种族中自由宣言1个种族
		race=Duel.AnnounceRace(tp,1,RACE_ALL)
	end
	-- 提示发动者宣言1个属性
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATTRIBUTE)  --"请选择要宣言的属性"
	if RACE_ALL&~tc:GetRace()==0 or race==tc:GetRace() then
		-- 若对象怪兽已持有全部种族，或刚宣言的种族与对象当前种族相同，则限定只能宣言与当前不同的属性
		att=Duel.AnnounceAttribute(tp,1,ATTRIBUTE_ALL&~tc:GetAttribute())
	else
		-- 否则允许从全部属性中自由宣言1个属性
		att=Duel.AnnounceAttribute(tp,1,ATTRIBUTE_ALL)
	end
	e:SetLabel(race,att)
end
-- ②效果处理函数：读取已宣言的种族与属性，使仍与连锁相关的表侧表示对象怪兽直到对方回合结束时变更为宣言的种族和属性
function s.raop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local race,att=e:GetLabel()
	-- 获取发动时选择的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsFaceup() and tc:IsType(TYPE_MONSTER) then
		-- 那只怪兽直到对方回合结束时变成宣言的种族
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_RACE)
		e1:SetValue(race)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN)
		tc:RegisterEffect(e1)
		-- 那只怪兽直到对方回合结束时变成宣言的属性
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_CHANGE_ATTRIBUTE)
		e2:SetValue(att)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN)
		tc:RegisterEffect(e2)
	end
end
